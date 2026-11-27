#!/usr/bin/env python3
"""Tutorial runner: independent checks, repeatable setup, no exam timer."""
import argparse, json, os, pathlib, subprocess, sys
ROOT=pathlib.Path(__file__).resolve().parent
LABS=sorted((ROOT/'exercises').glob('[0-9][0-9]-*'))
def meta(p): return json.loads((p/'lab.json').read_text())
def run(cmd,p,timeout=600,capture=False):
    env={**os.environ,'LAB_DIR':str(p),'LAB_ROOT':str(ROOT),'LAB_NS':'ckne-'+p.name[:2]}
    try:
        return subprocess.run(['bash','-c',cmd],cwd=p,env=env,timeout=timeout,text=True,stdout=subprocess.PIPE if capture else None,stderr=subprocess.STDOUT if capture else None)
    except subprocess.TimeoutExpired:
        return subprocess.CompletedProcess(cmd,124,'Timed out')
def main():
    parser=argparse.ArgumentParser();parser.add_argument('action',choices=['list','question','setup','check','verify','hint','solution','solve','cleanup','reset','env','preflight','shell','path']);parser.add_argument('id',nargs='?');parser.add_argument('--yes',action='store_true');parser.add_argument('--verbose',action='store_true');a=parser.parse_args()
    if a.action=='list':
        for p in LABS:
            m=meta(p);print(f'{p.name[:2]}  {m["environment"]:12} {m["title"]}')
        return 0
    if a.action=='env':
        if a.id not in ['standard','bare','cilium','multus','istio','bgp','multicluster','inference']:parser.error('choose standard, bare, cilium, multus, istio, bgp, multicluster or inference')
        if not a.yes:parser.error('environment creation changes a disposable host/cluster; rerun with --yes')
        return run(f'bash "$LAB_ROOT/environments/bootstrap.sh" {a.id}',ROOT).returncode
    if a.action=='preflight':return run('bash "$LAB_ROOT/environments/preflight.sh"',ROOT).returncode
    p=next((p for p in LABS if a.id and p.name.startswith(a.id.zfill(2)+'-')),None)
    if p is None:parser.error('choose a lab number, 01–22')
    m=meta(p)
    if a.action=='path':print(p);return 0
    if a.action=='shell':
        env={**os.environ,'LAB_DIR':str(p),'LAB_ROOT':str(ROOT),'LAB_NS':'ckne-'+p.name[:2]}
        print('Lab directory:',p,'| namespace:',env['LAB_NS'],flush=True)
        return subprocess.call(['bash','--rcfile',str(ROOT/'common.sh'),'-i'],cwd=p,env=env)
    if a.action in ('question','hint','solution'):
        print((p/({'question':'README.md','hint':'hints.md','solution':'solution.md'}[a.action])).read_text());return 0
    if a.action in ('check','verify'):
        print(f'{p.name}: {m["title"]}\nContext: ',end='',flush=True)
        if run('kubectl config current-context && kubectl get --raw=/readyz --request-timeout=5s >/dev/null',p,12).returncode:
            print('BLOCKED: Kubernetes context/API is not available. Run preflight.');return 2
        passed=0;blocked=0
        for c in m['checks']:
            r=run('source "$LAB_ROOT/common.sh"; '+c['command'],p,c.get('timeout',35),True)
            state='PASS' if r.returncode==0 else 'BLOCKED' if r.returncode in (42,124,127) else 'TODO'
            passed+=state=='PASS';blocked+=state=='BLOCKED'
            print(f'[{state:7}] {c["label"]}')
            if state!='PASS':print('          '+c['feedback'])
            if a.verbose and r.stdout:print('          '+r.stdout.strip()[-1200:].replace('\n','\n          '))
        n=len(m['checks']);print(f'\nCompleted: {passed}/{n} | Remaining: {n-passed} | Blocked: {blocked}')
        if passed<n:print(f'Use ./lab.sh hint {p.name[:2]} or rerun check --verbose.')
        return 0 if passed==n else 1
    if not a.yes:parser.error('Use --yes to confirm this is a disposable training cluster; setup/reset/solve/cleanup mutate resources.')
    if a.action in ('setup','solve','reset','cleanup'):
        context=run('kubectl config current-context',p,10,True)
        if context.returncode:
            print('No active Kubernetes context');return 2
        expected={'bare':'kind-ckne-bare','cilium':'kind-ckne-cilium','multus':'kind-ckne-multus','bgp':'kind-ckne-bgp','multicluster':'kind-ckne-mesh1','inference':'kind-ckne-inference'}.get(m['environment'])
        if expected and context.stdout.strip()!=expected and os.getenv('CKNE_ALLOW_CUSTOM_CONTEXT')!='1':
            print(f'Expected context {expected}; got {context.stdout.strip()}. Set CKNE_ALLOW_CUSTOM_CONTEXT=1 only on your equivalent disposable cluster.');return 2
    if a.action=='reset':
        r=run('bash cleanup.sh',p); 
        if r.returncode:return r.returncode
        a.action='setup'
    if a.action=='setup':
        existing=run('kubectl get ns "$LAB_NS" --ignore-not-found -o name',p,15,True)
        if existing.returncode:return existing.returncode
        if existing.stdout.strip():
            print('Lab namespace exists; use reset or continue the current exercise.');return 2
    f={'setup':'setup.sh','cleanup':'cleanup.sh','solve':'solve.sh'}[a.action]
    return run('bash '+f,p).returncode
if __name__=='__main__':sys.exit(main())
