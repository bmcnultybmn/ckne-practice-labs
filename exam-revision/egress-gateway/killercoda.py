#!/usr/bin/env python3
"""Original CKNE practice exercises for the disposable KillerCoda Egress Gateway playground."""
import argparse
import ipaddress
import json
import os
import pathlib
import re
import shlex
import subprocess
import sys
import time
import uuid

HERE = pathlib.Path(__file__).resolve().parent
STATE = HERE / '.egress-state.json'
NS, OTHER = 'ckne-egress-revision', 'ckne-egress-revision-other'
SOURCE, GATEWAY, DEVICE = 'controlplane', 'node01', 'legacy0'
LEGACY = ipaddress.IPv4Network('172.31.0.0/24')
PROVIDER_API = '172.31.0.2'
TARGETS = ['ckne-revision-legacy-a', 'ckne-revision-legacy-b']
POLICIES = ['ckne-egress-revision-main', 'ckne-egress-revision-other']
CRD = 'ciliumegressgatewaypolicies.cilium.io'
KEYS = ['enable-egress-gateway', 'enable-bpf-masquerade', 'kube-proxy-replacement']
CONTEXT = None


def run(args, *, data=None, timeout=60, allow_fail=False):
    p = subprocess.run(args, input=data, text=True, capture_output=True, timeout=timeout)
    if p.returncode and not allow_fail:
        raise RuntimeError(f'{shlex.join(args)}: {p.stderr.strip() or p.stdout.strip()}')
    return p if allow_fail else p.stdout.strip()


def k(*args, **kw):
    return run(['kubectl', '--context', CONTEXT, *args], **kw)


def obj(*args):
    return json.loads(k(*args, '-o', 'json'))


def apply(value):
    return k('apply', '-f', '-', data=json.dumps(value))


def remote(*args, timeout=60):
    return run(['ssh', '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=8',
                '-o', 'StrictHostKeyChecking=accept-new', GATEWAY, shlex.join(args)], timeout=timeout)


def save(s):
    tmp = STATE.with_suffix('.tmp')
    tmp.write_text(json.dumps(s, indent=2) + '\n')
    tmp.replace(STATE)


def state():
    if not STATE.exists():
        raise RuntimeError('No active lab. Run setup first.')
    s = json.loads(STATE.read_text())
    if CONTEXT != s['context'] or obj('get', 'ns', 'kube-system')['metadata']['uid'] != s['uid']:
        raise RuntimeError('Cluster identity changed. Refusing to modify another cluster.')
    return s


def config():
    return obj('-n', 'kube-system', 'get', 'cm', 'cilium-config')['data']


def patch_egress(value):
    k('-n', 'kube-system', 'patch', 'cm', 'cilium-config', '--type=merge',
      '-p', json.dumps({'data': {'enable-egress-gateway': value}}))
    for kind in ('ds/cilium', 'deploy/cilium-operator'):
        print(k('-n', 'kube-system', 'rollout', 'restart', kind))
    for kind in ('ds/cilium', 'deploy/cilium-operator'):
        print(k('-n', 'kube-system', 'rollout', 'status', kind, '--timeout=240s', timeout=250))


def legacy_network():
    ids = remote('docker', 'network', 'ls', '-q').splitlines()
    if not ids:
        raise RuntimeError('No Docker networks on node01.')
    networks = json.loads(remote('docker', 'network', 'inspect', *ids))
    matches = [n for n in networks if any(c.get('Subnet') == str(LEGACY) for c in ((n.get('IPAM') or {}).get('Config') or []))]
    if len(matches) != 1:
        raise RuntimeError('Expected exactly one provider legacy Docker network 172.31.0.0/24.')
    n = matches[0]
    if (n.get('Options') or {}).get('com.docker.network.bridge.name') != DEVICE:
        raise RuntimeError('Provider legacy network does not use bridge legacy0.')
    if not any(x.get('IPv4Address', '').split('/')[0] == PROVIDER_API for x in (n.get('Containers') or {}).values()):
        raise RuntimeError('Provider legacy-api 172.31.0.2 is missing; start the dedicated playground.')
    return n


def bridge_ips():
    infos = json.loads(remote('ip', '-j', '-4', 'addr', 'show', 'dev', DEVICE))
    return [a['local'] for n in infos for a in n['addr_info'] if a['family'] == 'inet']


def choose_secondary(net, ips):
    used = {ipaddress.IPv4Address(x) for x in ips}
    used.update(ipaddress.IPv4Interface(c['IPv4Address']).ip for c in (net.get('Containers') or {}).values() if c.get('IPv4Address'))
    used.update(ipaddress.IPv4Address(c['Gateway']) for c in ((net.get('IPAM') or {}).get('Config') or []) if c.get('Gateway'))
    for candidate in reversed(list(LEGACY.hosts())):
        if candidate not in used:
            return str(candidate)
    raise RuntimeError('No unallocated secondary IP in the dedicated legacy bridge.')


def workloads(uid):
    for ns in (NS, OTHER):
        apply({'apiVersion':'v1','kind':'Namespace','metadata':{'name':ns,'labels':{'ckne-egress-owner':uid}}})


def pod(ns, name, app, node, web=False):
    container = {'name':'app', 'image':'nginx:1.27-alpine'} if web else {
        'name':'app', 'image':'curlimages/curl:8.12.1', 'command':['sleep','86400']}
    return {'apiVersion':'v1','kind':'Pod','metadata':{'namespace':ns,'name':name,'labels':{'app':app}},
            'spec':{'nodeName':node,'tolerations':[{'operator':'Exists'}],'containers':[container]}}


def policy(name, selectors, destinations, exclusions, host, ip=None):
    gw = {'nodeSelector':{'matchLabels':{'kubernetes.io/hostname':host}}}
    if ip:
        gw['egressIP'] = ip
    else:
        gw['interface'] = DEVICE
    return {'apiVersion':'cilium.io/v2','kind':'CiliumEgressGatewayPolicy','metadata':{'name':name},
            'spec':{'selectors':[{'podSelector':{'matchLabels':{'io.kubernetes.pod.namespace':ns,'app':label}}} for ns,label in selectors],
                    'destinationCIDRs':destinations, **({'excludedCIDRs':exclusions} if exclusions else {}), 'egressGateway':gw}}


def expected(s, q):
    a,b = [x+'/32' for x in s['targets']]
    dest = ['0.0.0.0/0'] if q == 3 else [str(LEGACY)] if q == 4 else [a]
    exc = [s['pod_cidr'],s['service_cidr']] if q == 3 else [b] if q == 4 else []
    selectors = [(NS,'exporter')] + ([(NS,'reporter')] if q == 6 else [])
    result = [policy(POLICIES[0], selectors, dest, exc, s['gateway_host'], s['secondary'] if q in (2,3,5,6) else None)]
    if q == 6:
        result.append(policy(POLICIES[1], [(OTHER,'exporter')], [b], [], s['gateway_host'], s['bridge_ip']))
    return result


def cidrs():
    p = k('-n','kube-system','get','cm','kubeadm-config','-o','json',allow_fail=True)
    if p.returncode:
        return None,None
    cfg = json.loads(p.stdout)['data']['ClusterConfiguration']
    values = []
    for key in ('podSubnet','serviceSubnet'):
        m = re.search(r'^\s*'+key+r':\s*[\"\']?([^\s\"\']+)', cfg, re.M)
        try:
            values.append(str(ipaddress.IPv4Network(m.group(1))) if m else None)
        except ValueError:
            values.append(None)
    return tuple(values)


def request(ns, name, url):
    return k('-n',ns,'exec',name,'--','curl','-fsS','--connect-timeout','2','--max-time','4',url,
             timeout=12,allow_fail=True)


def observe(s, ns, podname, index, expect, attempts=8):
    """Positive: match actual nginx source IP; negative: curl must time out, with no request log."""
    details = ''
    for turn in range(attempts):
        tag = 'ckne-'+uuid.uuid4().hex
        p = request(ns,podname,f'http://{s["targets"][index]}/?{tag}')
        logs = remote('docker','logs','--tail','100',TARGETS[index])
        hits = [x.split()[0] for x in logs.splitlines() if tag in x]
        if expect is None:
            # curl exits 7 or 28 for connection failure/timeout. Distinguish this from kubectl failures.
            genuine_failure = ('curl:' in p.stderr and ('(7)' in p.stderr or '(28)' in p.stderr))
            if p.returncode and genuine_failure and not hits:
                return True,f'{ns}/{podname} -> target {index+1}: unreachable as required'
        elif p.returncode == 0 and hits and hits[-1] == expect:
            return True,f'{ns}/{podname} -> target {index+1}: source {expect}'
        details = f'{ns}/{podname} -> {s["targets"][index]}: observed {hits[-1] if hits else "no log"}; curl exit {p.returncode}; expected {expect or "unreachable"}'
        if turn+1 < attempts:
            time.sleep(2)
    return False,details


QUESTIONS = {
1: ('Basic policy', 8, 'Create a CiliumEgressGatewayPolicy named ckne-egress-revision-main. It must select only pods labelled app=exporter in namespace ckne-egress-revision. Route traffic to Target A only (its IP as a /32) through node01. Select the gateway using its hostname label and interface legacy0; do not specify egressIP. Do not route Target B or unrelated pods through the gateway.'),
2: ('Explicit secondary address', 10, 'Create ckne-egress-revision-main for app=exporter in ckne-egress-revision only. Send target A (/32) through node01, explicitly selecting the secondary IP already assigned to legacy0. Do not edit node interfaces. Verify the source address; target B and other controlplane pods remain unreachable.'),
3: ('Enable and configure', 15, 'Egress Gateway was disabled by setup. Enable it in kube-system/cilium-config and restart the agent and operator; configure ckne-egress-revision-main for app=exporter in ckne-egress-revision. Route 0.0.0.0/0 through node01 using the provided secondary IP EXCEPT the actual Pod and Service CIDRs. Save both agents\' BPF maps to evidence.txt. A and B must work with that source; internal HTTP/DNS stay healthy.'),
4: ('Destination exception', 12, 'Create ckne-egress-revision-main for app=exporter in ckne-egress-revision. Route the entire legacy network 172.31.0.0/24 via node01 interface legacy0 except target B (/32). Do not narrow the destination to target A. A must work; B and unselected controlplane pods must remain unreachable.'),
5: ('Diagnose and repair', 18, 'The existing ckne-egress-revision-main policy is broken. Find and fix the selector and gateway while preserving the name. Only app=exporter in ckne-egress-revision should reach target A (/32) via node01 using the secondary IP. Target B and unrelated pods must remain unreachable. Save BPF maps to evidence.txt. Do not modify interfaces or redeploy Cilium.'),
6: ('Independent policies on one gateway', 22, 'Create two policies. ckne-egress-revision-main selects exporter AND reporter in ckne-egress-revision (two separate pod selectors) for target A (/32) via node01, using the secondary IP. ckne-egress-revision-other selects only exporter in ckne-egress-revision-other for target B (/32) via node01, using the bridge primary IP explicitly. Cross-target and unrelated controlplane traffic remains unreachable. Save both BPF maps to evidence.txt. The original Kind lab remains the two-physical-gateway exercise.'),
}


DOC_REFERENCES = {
    1: [["Selecting source pods","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods"],["Selecting the destination","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-the-destination"],["Selecting and configuring the gateway node","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node"],["Example Egress Gateway policy","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#example-policy"]],
    2: [["Selecting source pods","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods"],["Selecting and configuring the gateway node","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node"],["Selection of the egress network interface","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selection-of-the-egress-network-interface"],["Testing and verifying the setup","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#verify-the-setup"]],
    3: [["Enable Egress Gateway and prerequisites","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#enable-egress-gateway"],["Selecting the destination","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-the-destination"],["Selecting and configuring the gateway node","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node"],["Cilium BPF egress map command","https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_egress_list/"]],
    4: [["Selecting source pods","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods"],["Selecting the destination","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-the-destination"],["Selecting and configuring the gateway node","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node"],["Example Egress Gateway policy","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#example-policy"]],
    5: [["Selecting source pods","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods"],["Selecting and configuring the gateway node","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node"],["Troubleshooting Egress Gateway","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#troubleshooting"],["Cilium BPF egress map command","https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_egress_list/"]],
    6: [["Policy metadata and namespace scope","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#metadata"],["Selecting source pods","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods"],["Selecting the destination","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-the-destination"],["Selecting and configuring the gateway node","https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node"],["Cilium BPF egress map command","https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_egress_list/"]],
}


def question_md(q, s):
    title, minutes, task = QUESTIONS[q]
    target_a, target_b = s['targets']
    lines = [
        f'# Egress Gateway {q:02d} — {title}',
        f'**{minutes} minutes | 8 practice marks**',
        '## Environment (actual values for this session)',
        f'- Target A: {target_a} — HTTP server A, http://{target_a}/',
        f'- Target B: {target_b} — HTTP server B, http://{target_b}/',
        f'- Client: {NS}/client (app=exporter), on {s["source"]}',
        f'- Gateway node: {s["gateway"]} (hostname label: {s["gateway_host"]})',
        f'- Gateway interface: {DEVICE}, primary IP: {s["bridge_ip"]}',
    ]
    if s.get('secondary'):
        lines.append(f'- Gateway secondary IP: {s["secondary"]}')
    if q == 3:
        lines.extend([f'- Pod CIDR: {s["pod_cidr"]}', f'- Service CIDR: {s["service_cidr"]}'])
    task = re.sub(r'\btarget A\b', f'Target A ({target_a})', task, flags=re.IGNORECASE)
    task = re.sub(r'\btarget B\b', f'Target B ({target_b})', task, flags=re.IGNORECASE)
    lines.extend(['', '## Your task', '', task, ''])
    if q == 1:
        lines.extend([
            '## Expected results',
            f'- Client to http://{target_a}/: succeeds via the gateway.',
            f'- Client to http://{target_b}/: fails (no egress gateway for this destination).',
            f'- Unrelated pod to http://{target_a}/: fails.',
            '',
        ])
    lines.extend(['## Documentation — exam-style references', ''])
    lines.extend(f'- [{label}]({url})' for label, url in DOC_REFERENCES[q])
    lines.extend(['', 'Use these public vendor references during practice; check the current exam\'s permitted resources separately.', ''])
    lines.extend(['Run bash check.sh after completing the task.',
                  'Solutions: bash solution.sh only after attempting.',
                  'Cleanup: bash cleanup.sh --yes.'])
    return '\n\n'.join(lines[:3]) + '\n' + '\n'.join(lines[3:]) + '\n'


def write_question(q, s):
    d = HERE / f'{q:02d}'
    d.mkdir(exist_ok=True)
    (d/'QUESTION.md').write_text(question_md(q, s))
    env = {
        'target_a': s['targets'][0],
        'target_b': s['targets'][1],
        'client_namespace': NS,
        'client_pod': 'client',
        'client_label': 'app=exporter',
        'client_node': s['source'],
        'gateway_node': s['gateway'],
        'gateway_hostname_label': s['gateway_host'],
        'gateway_interface': DEVICE,
        'gateway_primary_ip': s['bridge_ip'],
        'gateway_secondary_ip': s.get('secondary'),
        'legacy_cidr': str(LEGACY),
        'pod_cidr': s.get('pod_cidr'),
        'service_cidr': s.get('service_cidr'),
        'other_namespace': OTHER,
    }
    (d/'environment.json').write_text(json.dumps(env,indent=2)+'\n')
    return d


def make_files(q, s):
    d = write_question(q, s)
    for action in ('check','cleanup','maps','solution'):
        (d/f'{action}.sh').write_text(f'#!/usr/bin/env bash\nset -euo pipefail\ncd "$(dirname "${{BASH_SOURCE[0]}}")"\nexec python3 ../killercoda.py {action} {q} "$@"\n')
    if q == 3:
        (d/'policy-template.yaml').write_text('''apiVersion: cilium.io/v2
kind: CiliumEgressGatewayPolicy
metadata:
  name: ckne-egress-revision-main
spec:
  selectors:
  - podSelector:
      matchLabels:
        ___: ___
        app: ___
  destinationCIDRs: [___]
  excludedCIDRs: [___, ___]
  egressGateway:
    nodeSelector:
      matchLabels:
        ___: ___
    egressIP: ___
''')
    print(question_md(q, s))
    print(f'READY. Work in {d}.')


def setup(q):
    if STATE.exists():
        raise RuntimeError('Existing lab state. Run its cleanup before starting another.')
    nodes = {n['metadata']['name']:n for n in obj('get','nodes')['items']}
    if set(nodes) != {SOURCE,GATEWAY} or not all(any(c['type']=='Ready' and c['status']=='True' for c in n['status']['conditions']) for n in nodes.values()):
        raise RuntimeError('Expected ready controlplane and node01 in the dedicated two-node playground.')
    net = legacy_network()
    ips = bridge_ips()
    if not ips or ipaddress.IPv4Address(ips[0]) not in LEGACY:
        raise RuntimeError('legacy0 has no primary legacy-network IPv4 address.')
    c=config()
    if any(c.get(key)!='true' for key in KEYS):
        raise RuntimeError('Egress prerequisites not enabled. Wait for the dedicated playground to finish starting.')
    if obj('get',CRD)['items']:
        raise RuntimeError('Existing Egress Gateway policies present. Start a fresh playground first.')
    for ns in (NS,OTHER):
        if k('get','ns',ns,'--ignore-not-found','-o','name'):
            raise RuntimeError(f'{ns} already exists.')
    docker_names=remote('docker','ps','-a','--format','{{.Names}}').splitlines()
    if any(n in docker_names for n in TARGETS):
        raise RuntimeError('Lab-owned container names already present; start a fresh playground.')
    pc,sc=cidrs()
    if q==3 and not all((pc,sc)):
        raise RuntimeError('Cannot discover both Pod and Service CIDRs in kubeadm-config (needed for Q03).')
    s={'uid':obj('get','ns','kube-system')['metadata']['uid'],'context':CONTEXT,'question':q,
       'source':SOURCE,'gateway':GATEWAY,'gateway_host':nodes[GATEWAY]['metadata']['labels']['kubernetes.io/hostname'],
       'bridge_ip':ips[0],'secondary':None,'targets':[],'network':net['Name'],
       'pod_cidr':pc,'service_cidr':sc,'created_ns':[],'created_targets':[],
       'original_egress':c['enable-egress-gateway'],'changed_config':False}
    save(s)
    for ns in (NS,OTHER):
        s['created_ns'].append(ns); save(s)
        apply({'apiVersion':'v1','kind':'Namespace','metadata':{'name':ns,'labels':{'ckne-egress-owner':s['uid']}}})
    for name in TARGETS:
        s['created_targets'].append(name); save(s)
        remote('docker','run','-d','--name',name,'--label','ckne-egress-owner='+s['uid'],'--network',s['network'],'nginx:1.27-alpine',timeout=240)
        data=json.loads(remote('docker','inspect',name))[0]
        s['targets'].append(data['NetworkSettings']['Networks'][s['network']]['IPAddress']); save(s)
    if q in (2,3,5,6):
        s['secondary']=choose_secondary(legacy_network(),bridge_ips()); save(s)
        remote('ip','addr','add',s['secondary']+'/32','dev',DEVICE)
    for ns,name,app,node,web in [(NS,'client','exporter',SOURCE,False),(NS,'reporter','reporter',SOURCE,False),
                                 (NS,'bystander','unrelated',SOURCE,False),(OTHER,'client','exporter',SOURCE,False),
                                 (NS,'gateway-test','unrelated',GATEWAY,False),(NS,'internal','internal',GATEWAY,True)]:
        apply(pod(ns,name,app,node,web))
    apply({'apiVersion':'v1','kind':'Service','metadata':{'name':'internal','namespace':NS},'spec':{'selector':{'app':'internal'},'ports':[{'port':80,'targetPort':80}]}})
    for ns in (NS,OTHER):
        print(k('-n',ns,'wait','--for=condition=Ready','pod','--all','--timeout=180s',timeout=190))
    # Verify both sides of the actual provider routing boundary before injecting faults.
    for i in range(2):
        p=request(NS,'gateway-test',f'http://{s["targets"][i]}/')
        if p.returncode:
            raise RuntimeError('Gateway-local baseline cannot reach legacy target: '+p.stderr)
        ok,detail=observe(s,NS,'client',i,None,attempts=2)
        if not ok:
            raise RuntimeError('Controlplane boundary baseline failed: '+detail)
    if request(NS,'client','http://internal').returncode:
        raise RuntimeError('Internal Service baseline failed.')
    if q==3:
        s['changed_config']=True; save(s); patch_egress('false')
    if q==5:
        apply(policy(POLICIES[0],[(OTHER,'reporter')],[s['targets'][0]+'/32'],[],'missing-egress-node',s['secondary']))
    save(s); make_files(q,s)


def maps(s):
    lines=[]
    for node in (SOURCE,GATEWAY):
        items=obj('-n','kube-system','get','pods','-l','k8s-app=cilium','--field-selector','spec.nodeName='+node)['items']
        name=next(p['metadata']['name'] for p in items if p['status']['phase']=='Running')
        lines.append(node+'\n'+k('-n','kube-system','exec',name,'-c','cilium-agent','--','cilium-dbg','bpf','egress','list'))
    return '\n\n'.join(lines)


def canonical(p):
    spec=p['spec']; gw=spec['egressGateway']
    return (sorted(json.dumps(x,sort_keys=True) for x in spec['selectors']),sorted(spec['destinationCIDRs']),
            sorted(spec.get('excludedCIDRs',[])),gw['nodeSelector'],gw.get('interface'),gw.get('egressIP'))


def check(q,s):
    if s['question'] != q:
        raise RuntimeError('Wrong question; clean up the active one first.')
    points=[]
    def mark(label, fn):
        try: ok,detail=fn()
        except (RuntimeError,KeyError,StopIteration,AssertionError,subprocess.TimeoutExpired) as e: ok,detail=False,str(e)
        points.append(2 if ok else 0); print(f'{"PASS" if ok else "TODO"} {points[-1]}/2 {label}: {detail}',flush=True)
    def shape():
        for p in expected(s,q):
            actual=obj('get',CRD,p['metadata']['name'])
            if canonical(actual)!=canonical(p): return False,'Policy fields differ from the requested shape.'
        return True,'Policy fields match.'
    mark('Policy structure',shape)
    ip=s['secondary'] if q in (2,3,5,6) else s['bridge_ip']
    mark('Actual source NAT',lambda:observe(s,NS,'client',0,ip))
    def scope():
        tests=[(NS,'bystander',0,None),(OTHER,'client',0,None),(NS,'client',1,ip if q==3 else None),
               (NS,'reporter',0,ip if q==6 else None),(OTHER,'client',1,s['bridge_ip'] if q==6 else None)]
        if q==6: tests.append((NS,'reporter',1,None))
        for n,p,i,want in tests:
            ok,msg=observe(s,n,p,i,want,attempts=3)
            if not ok: return False,msg
        return True,'Positive and negative legacy-network boundaries match.'
    mark('Policy scope and exclusions',scope)
    def health():
        if any(config().get(x)!='true' for x in KEYS):return False,'Cilium prerequisites not enabled.'
        if request(NS,'client','http://internal').returncode:return False,'Internal DNS or HTTP failed.'
        dump=maps(s);print(dump)
        if q in (3,5,6):
            f=HERE/f'{q:02d}'/'evidence.txt'
            podip=obj('-n',NS,'get','pod','client')['status']['podIP']
            if not f.exists() or podip not in f.read_text() or ip not in f.read_text():return False,'Save your own live BPF maps to evidence.txt.'
        return True,'Internal Service, Cilium configuration and map inspection passed.'
    mark('Internal traffic and evidence',health)
    print(f'Practice score: {sum(points)}/8 (not an exam score)'); return 0 if sum(points)==8 else 1


def cleanup(s):
    k('delete',CRD,*POLICIES,'--ignore-not-found')
    if s['changed_config']:patch_egress(s['original_egress'])
    for ns in s['created_ns']:
        raw=k('get','ns',ns,'--ignore-not-found','-o','json')
        if not raw:continue
        if json.loads(raw)['metadata'].get('labels',{}).get('ckne-egress-owner')!=s['uid']:
            raise RuntimeError('Namespace ownership mismatch; refusing deletion.')
        print(k('delete','ns',ns,'--wait=true','--timeout=180s',timeout=190))
    if s['secondary'] and s['secondary'] in bridge_ips():remote('ip','addr','del',s['secondary']+'/32','dev',DEVICE)
    names=remote('docker','ps','-a','--format','{{.Names}}').splitlines()
    for name in s['created_targets']:
        if name not in names:continue
        data=json.loads(remote('docker','inspect',name))[0]
        if data['Config']['Labels'].get('ckne-egress-owner')!=s['uid']:raise RuntimeError('Target ownership mismatch; refusing deletion.')
        remote('docker','rm','-f',name)
    STATE.unlink(); print('Cleaned the revision lab only. Provider legacy network and API untouched.')


def main():
    global CONTEXT
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('action',choices=['setup','check','cleanup','maps','solution','question']);p.add_argument('question',type=int,choices=range(1,7));p.add_argument('--yes',action='store_true'); a=p.parse_args()
    if a.action in ('setup','cleanup') and not a.yes:p.error('--yes confirms you are in the disposable dedicated KillerCoda playground')
    try:
        CONTEXT=run(['kubectl','config','current-context'])
        if a.action=='setup':setup(a.question)
        else:
            s=state()
            if s['question']!=a.question:raise RuntimeError('Wrong question number for active lab.')
            if a.action=='question':
                write_question(a.question, s)
                print(question_md(a.question, s))
            if a.action=='check':return check(a.question,s)
            if a.action=='cleanup':cleanup(s)
            if a.action=='maps':print(maps(s))
            if a.action=='solution':
                if a.question==3:print('Enable enable-egress-gateway and restart Cilium agents and operator before applying.')
                for policy_obj in expected(s,a.question):print(json.dumps(policy_obj,indent=2))
        return 0
    except (RuntimeError,ValueError,KeyError,StopIteration,OSError,subprocess.TimeoutExpired) as e:
        print('BLOCKED:',e,file=sys.stderr)
        if STATE.exists(): print('Partial state retained; run python3 killercoda.py cleanup with the active question number and --yes in the same disposable playground.',file=sys.stderr)
        return 2


if __name__=='__main__':sys.exit(main())
