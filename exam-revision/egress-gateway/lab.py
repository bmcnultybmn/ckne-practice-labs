#!/usr/bin/env python3
"""Six isolated Egress Gateway drills for kind-ckne-cilium. Requires Python 3."""
import argparse
import ipaddress
import json
import pathlib
import subprocess
import sys
import time
import uuid

CTX = "kind-ckne-cilium"
NS = "ckne-egress-revision"
OTHER = NS + "-other"
TARGETS = ("ckne-egress-revision-a", "ckne-egress-revision-b")
POLICIES = ("ckne-egress-revision-main", "ckne-egress-revision-other")
CRD = "ciliumegressgatewaypolicies.cilium.io"
STATE = pathlib.Path("/tmp/ckne-egress-revision-state.json")
HERE = pathlib.Path(__file__).resolve().parent
K = ["kubectl", "--context", CTX]
CONFIG = ("enable-egress-gateway", "enable-bpf-masquerade", "kube-proxy-replacement")

def run(*args, input=None, timeout=180, quiet=False):
    p = subprocess.run(args, input=input, text=True, capture_output=True, timeout=timeout)
    if p.returncode:
        raise RuntimeError(f"{' '.join(args)}: {p.stderr.strip() or p.stdout.strip()}")
    if not quiet and p.stderr.strip():
        print(p.stderr.strip(), file=sys.stderr)
    return p.stdout.strip()

def k(*args, **kw):
    return run(*K, *args, **kw)

def obj(*args):
    return json.loads(k(*args, "-o", "json"))

def apply(resource):
    return k("apply", "-f", "-", input=json.dumps(resource))

def cluster_uid():
    if run("kubectl", "config", "current-context") != CTX:
        raise RuntimeError(f"Switch to the disposable {CTX} context first.")
    return obj("get", "namespace", "kube-system")["metadata"]["uid"]

def config():
    return obj("-n", "kube-system", "get", "cm", "cilium-config")["data"]

def rollout():
    for kind in ("ds/cilium", "deploy/cilium-operator"):
        print(k("-n", "kube-system", "rollout", "restart", kind))
    for kind in ("ds/cilium", "deploy/cilium-operator"):
        print(k("-n", "kube-system", "rollout", "status", kind, "--timeout=240s", timeout=250))

def patch_config(values):
    k("-n", "kube-system", "patch", "cm", "cilium-config", "--type=merge",
      "-p", json.dumps({"data": values}))
    rollout()

def state():
    if not STATE.exists():
        raise RuntimeError("No setup state. Run setup first.")
    s = json.loads(STATE.read_text())
    if s["uid"] != cluster_uid():
        raise RuntimeError("Cluster changed; refusing to operate on a different cluster.")
    return s

def save(s):
    STATE.write_text(json.dumps(s, indent=2))

def pod(ns, name, app, node, web=False):
    return {"apiVersion": "v1", "kind": "Pod",
            "metadata": {"name": name, "namespace": ns, "labels": {"app": app}},
            "spec": {"nodeName": node, "containers": [
                {"name": "app", "image": "nginx:1.27-alpine"} if web else
                {"name": "app", "image": "curlimages/curl:8.12.1", "command": ["sleep", "86400"]}]}}

def policy(name, selectors, dest, exclusions, node_label, ip=None):
    g = {"nodeSelector": {"matchLabels": {"kubernetes.io/hostname": node_label}}}
    if ip is not None:
        g["egressIP"] = ip
    return {"apiVersion": "cilium.io/v2", "kind": "CiliumEgressGatewayPolicy",
            "metadata": {"name": name}, "spec": {
                "selectors": [{"podSelector": {"matchLabels": {
                    "io.kubernetes.pod.namespace": ns, "app": app}}} for ns, app in selectors],
                "destinationCIDRs": dest, "egressGateway": g,
                **({"excludedCIDRs": exclusions} if exclusions else {})}}

def node_ip(node):
    return next(x["address"] for x in node["status"]["addresses"]
                if x["type"] == "InternalIP" and ipaddress.ip_address(x["address"]).version == 4)

def network():
    return json.loads(run("docker", "network", "inspect", "kind"))[0]

def docker_ip(name):
    return json.loads(run("docker", "inspect", name))[0]["NetworkSettings"]["Networks"]["kind"]["IPAddress"]

def reserve_candidate(net, gateway_ip):
    sub = next(x for x in net["IPAM"]["Config"] if ipaddress.ip_address(gateway_ip) in ipaddress.ip_network(x["Subnet"]))
    subnet = ipaddress.ip_network(sub["Subnet"])
    used = {ipaddress.ip_interface(x["IPv4Address"]).ip for x in net["Containers"].values() if x.get("IPv4Address")}
    if sub.get("Gateway"):
        used.add(ipaddress.ip_address(sub["Gateway"]))
    # Pick from the high end of the dedicated Docker bridge, not a random host network.
    for n in range(2, min(subnet.num_addresses-1, 4096)):
        candidate = subnet.broadcast_address - n
        if candidate not in used:
            return str(candidate), str(subnet)
    raise RuntimeError("No free secondary address found on the isolated kind bridge.")

def test_http(ns, name, url):
    return k("-n", ns, "exec", name, "--", "curl", "-fsS", "--connect-timeout", "3", "--max-time", "6", url, timeout=15)

def observe(s, ns, podname, index, expect, attempts=8):
    """Send a fresh request and look for the exact URL marker in the external Nginx log."""
    for attempt in range(attempts):
        tag = "ckne-" + uuid.uuid4().hex
        try:
            test_http(ns, podname, f"http://{s['targets'][index]}/?{tag}")
            output = run("docker", "logs", "--tail", "100", TARGETS[index], quiet=True)
            matches = [line.split()[0] for line in output.splitlines() if tag in line]
            if matches and matches[-1] == expect:
                return True, f"{ns}/{podname} -> {s['targets'][index]}: source {expect}"
            detail = f"observed {matches[-1] if matches else 'no matching access log'}; expected {expect}"
        except (RuntimeError, subprocess.TimeoutExpired) as e:
            detail = str(e)
        if attempt+1 < attempts:
            time.sleep(2)
    return False, detail

def setup(q):
    uid = cluster_uid()
    if STATE.exists():
        raise RuntimeError("Previous lab state exists; run cleanup first.")
    c = config()
    if any(c.get(key) != "true" for key in CONFIG):
        raise RuntimeError("Use the existing cilium profile with all three egress prerequisites enabled.")
    if obj("get", CRD)["items"]:
        raise RuntimeError("Existing egress policies found. Clean up other labs yourself first.")
    for ns in (NS, OTHER):
        if k("get", "ns", ns, "--ignore-not-found", "-o", "name"):
            raise RuntimeError(f"{ns} already exists; refusing to overwrite.")
    names = run("docker", "ps", "-a", "--format", "{{.Names}}").splitlines()
    if any(n in names for n in TARGETS):
        raise RuntimeError("External target names already exist; refusing to overwrite.")
    workers = sorted([n for n in obj("get", "nodes")["items"]
                      if "node-role.kubernetes.io/control-plane" not in n["metadata"]["labels"]
                      and any(x["type"] == "Ready" and x["status"] == "True" for x in n["status"]["conditions"])],
                     key=lambda n: n["metadata"]["name"])
    if len(workers) < 2:
        raise RuntimeError("Two Ready worker nodes are required.")
    source, gateway = workers[:2]
    s = {"uid": uid, "question": q, "source": source["metadata"]["name"], "gateway": gateway["metadata"]["name"],
         "source_host": source["metadata"]["labels"]["kubernetes.io/hostname"],
         "gateway_host": gateway["metadata"]["labels"]["kubernetes.io/hostname"],
         "source_ip": node_ip(source), "gateway_ip": node_ip(gateway), "original": {key: c[key] for key in CONFIG},
         "secondary": None, "device": None, "targets": [], "created_ns": [], "created_targets": [], "changed_config": False}
    for n in (s["source"], s["gateway"]):
        if docker_ip(n) != node_ip(source if n == s["source"] else gateway):
            raise RuntimeError("Node IP differs from Docker kind network IP; this topology is unsupported.")
    cfg = obj("-n", "kube-system", "get", "cm", "kubeadm-config")["data"]["ClusterConfiguration"]
    import re
    for field, key in (("podSubnet", "pod_cidr"), ("serviceSubnet", "service_cidr")):
        m = re.search(r"^\s*"+field+r":\s*['\"]?([^\s'\"]+)", cfg, re.M)
        if not m:
            raise RuntimeError(f"Cannot discover {field} in kubeadm-config")
        s[key] = str(ipaddress.IPv4Network(m.group(1)))
    save(s)
    for ns in (NS, OTHER):
        apply({"apiVersion":"v1","kind":"Namespace","metadata":{"name":ns,"labels":{"ckne-egress-owner":uid}}})
        s["created_ns"].append(ns)
        save(s)
    for name in TARGETS:
        run("docker", "run", "-d", "--name", name, "--label", "ckne-egress-owner="+uid, "--network", "kind", "nginx:1.27-alpine", timeout=240)
        s["created_targets"].append(name)
        s["targets"].append(docker_ip(name))
        save(s)
    secondary, s["bridge_cidr"] = reserve_candidate(network(), s["gateway_ip"])
    if any(ipaddress.ip_network(s["bridge_cidr"]).overlaps(ipaddress.ip_network(s[x])) for x in ("pod_cidr","service_cidr")):
        raise RuntimeError("Docker bridge overlaps with the Kubernetes CIDRs.")
    if q in (2,3,5,6):
        route = json.loads(run("docker", "exec", s["gateway"], "ip", "-j", "route", "get", s["targets"][0]))[0]
        s["device"] = route["dev"]
        # Ensure no existing node already owns this address.
        for n in workers:
            addresses = run("docker", "exec", n["metadata"]["name"], "ip", "-4", "-o", "addr", "show")
            if secondary + "/" in addresses:
                raise RuntimeError("Candidate secondary IP already assigned on a worker.")
        s["secondary"] = secondary
        save(s)
        run("docker", "exec", s["gateway"], "ip", "addr", "add", secondary+"/32", "dev", s["device"])
    for ns, name, app, node, web in [
        (NS, "client", "exporter", s["source"], False),
        (NS, "reporter", "reporter", s["source"], False),
        (NS, "bystander", "unrelated", s["source"], False),
        (OTHER, "client", "exporter", s["gateway"], False),
        (NS, "internal", "internal", s["gateway"], True)]:
        apply(pod(ns,name,app,node,web))
    apply({"apiVersion":"v1","kind":"Service","metadata":{"name":"internal","namespace":NS},
           "spec":{"selector":{"app":"internal"},"ports":[{"port":80,"targetPort":80}]}})
    for ns in (NS, OTHER):
        print(k("-n",ns,"wait","--for=condition=Ready","pod","--all","--timeout=180s",timeout=190))
    # Verify both normal and cross-node datapaths and the un-NATed external observer, before adding faults.
    for ns,name,i,expected in [(NS,"client",0,s["source_ip"]),(NS,"client",1,s["source_ip"]),(OTHER,"client",1,s["gateway_ip"])]:
        ok, detail = observe(s, ns,name,i,expected)
        if not ok:
            raise RuntimeError("External baseline failed: "+detail)
    test_http(NS,"client","http://internal")
    if q == 3:
        s["changed_config"] = True
        save(s)
        patch_config({"enable-egress-gateway":"false"})
    if q == 5:
        # Valid resource with incorrect selector and nonexistent gateway label.
        apply(policy(POLICIES[0], [(OTHER,"reporter")], [s["targets"][0]+"/32"], [], "missing-egress-node", s["secondary"]))
    save(s)
    env = {"namespace":NS,"other_namespace":OTHER,**{x:s[x] for x in ("source","gateway","source_host","gateway_host","source_ip","gateway_ip","secondary","device","targets","bridge_cidr","pod_cidr","service_cidr")}}
    d = HERE / f"{q:02d}"
    (d / "environment.json").write_text(json.dumps(env,indent=2)+"\n")
    if q == 3:
        (d/"policy-template.yaml").write_text("""apiVersion: cilium.io/v2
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
""")
    print(json.dumps(env,indent=2))
    print("READY. Read QUESTION.md and start the timer. Run cleanup before the next question.")

def get_policy(name):
    return obj("get", CRD, name)["spec"]

def structural(s,q):
    p = get_policy(POLICIES[0])
    selectors = [(NS,"exporter")]+ ([(NS,"reporter")] if q==6 else [])
    g = p["egressGateway"]
    expected_selectors = [{"podSelector":{"matchLabels":{"app":app,"io.kubernetes.pod.namespace":ns}}} for ns,app in selectors]
    norm=lambda xs: sorted(json.dumps(x,sort_keys=True) for x in xs)
    # Allow alternatives in the dataplane tests, but these exercises require the stated exact selectors.
    assert norm(p["selectors"]) == norm(expected_selectors), "Main selector mismatch"
    dest = [s["targets"][0]+"/32"] if q in (1,2,5,6) else (["0.0.0.0/0"] if q==3 else [s["bridge_cidr"]])
    exc = [s["pod_cidr"],s["service_cidr"]] if q==3 else ([s["targets"][1]+"/32"] if q==4 else [])
    assert set(p["destinationCIDRs"])==set(dest), "Main destination mismatch"
    assert set(p.get("excludedCIDRs",[]))==set(exc), "Main exclusion mismatch"
    assert g["nodeSelector"]["matchLabels"]=={"kubernetes.io/hostname":s["gateway_host"]}, "Main gateway selector mismatch"
    assert "interface" not in g, "Use explicit IP or default, as requested"
    assert g.get("egressIP") == (s["secondary"] if q in (2,3,5,6) else None), "Egress IP mismatch"
    if q==6:
        p2=get_policy(POLICIES[1])
        assert p2["selectors"] == [{"podSelector":{"matchLabels":{"app":"exporter","io.kubernetes.pod.namespace":OTHER}}}]
        assert p2["destinationCIDRs"] == [s["targets"][1]+"/32"]
        assert not p2.get("excludedCIDRs",[]) and p2["egressGateway"]["nodeSelector"]["matchLabels"]=={"kubernetes.io/hostname":s["source_host"]}
        assert p2["egressGateway"].get("egressIP")==s["source_ip"] and "interface" not in p2["egressGateway"]
    return True,"Policy fields match"

def maps(s):
    lines=[]
    for node in (s["source"],s["gateway"]):
        items=obj("-n","kube-system","get","pods","-l","k8s-app=cilium","--field-selector","spec.nodeName="+node)["items"]
        name=next(p["metadata"]["name"] for p in items if p["status"]["phase"]=="Running")
        lines.append(node+"\n"+k("-n","kube-system","exec",name,"-c","cilium-agent","--","cilium-dbg","bpf","egress","list"))
    return "\n\n".join(lines)

def check(q):
    s=state()
    if s["question"]!=q:
        raise RuntimeError("Wrong question; clean up this lab first.")
    scores=[]
    def mark(label, f, points=2):
        try:
            ok, info=f()
        except (RuntimeError, AssertionError, KeyError, StopIteration, subprocess.TimeoutExpired) as e:
            ok,info=False,str(e) or "requirements not met"
        scores.append(points if ok else 0)
        print(f"{'PASS' if ok else 'TODO'} {points if ok else 0}/{points} {label}: {info}",flush=True)
    mark("Policy shape",lambda:structural(s,q))
    expected=s["secondary"] if q in (2,3,5,6) else s["gateway_ip"]
    mark("Selected client SNAT",lambda:observe(s,NS,"client",0,expected))
    def controls():
        tests=[(NS,"bystander",0,s["source_ip"]),(OTHER,"client",0,s["gateway_ip"])]
        tests.append((NS,"client",1,expected if q==3 else s["source_ip"]))
        if q==6:
            tests += [(NS,"reporter",0,expected),(NS,"reporter",1,s["source_ip"]),(OTHER,"client",1,s["source_ip"])]
        else:
            tests += [(NS,"reporter",0,s["source_ip"]),(OTHER,"client",1,s["gateway_ip"])]
        for t in tests:
            ok,detail=observe(s,*t,attempts=4)
            if not ok: return False,detail
        return True,"All positive and negative boundary checks passed"
    mark("Scope and exclusions",controls)
    def health():
        if any(config().get(x)!="true" for x in CONFIG): return False,"Cilium prerequisite off"
        test_http(NS,"client","http://internal")
        test_http(NS,"bystander","http://internal")
        k("-n","kube-system","rollout","status","ds/cilium","--timeout=15s",timeout=20)
        k("-n","kube-system","rollout","status","deploy/cilium-operator","--timeout=15s",timeout=20)
        # Fetch but don't pretend formatting of BPF dumps is portable between versions.
        m=maps(s)
        print("Live BPF egress maps:\n"+m)
        if q in (3,5,6):
            evidence=HERE/f"{q:02d}"/"evidence.txt"
            if not evidence.exists() or not evidence.read_text().strip():
                return False,"Save your own BPF map output to evidence.txt; inspect it against the live dump."
            src=obj("-n",NS,"get","pod","client")["status"]["podIP"]
            if src not in evidence.read_text() or expected not in evidence.read_text():
                return False,"Evidence must include selected client IP and egress IP."
        return True,"Prerequisites and internal HTTP/DNS healthy; inspect map manually"
    mark("Internal traffic and evidence",health)
    print(f"Automated score: {sum(scores)}/8 (not a certification score)")
    return 0 if sum(scores)==8 else 1

def cleanup():
    s=state()
    # Only delete fixed lab-owned resources. Policies were absent before setup.
    k("delete", CRD,*POLICIES,"--ignore-not-found")
    if s["changed_config"]:
        patch_config(s["original"])
    for ns in s["created_ns"]:
        owner=obj("get","ns",ns)["metadata"]["labels"].get("ckne-egress-owner")
        if owner!=s["uid"]: raise RuntimeError("Namespace ownership mismatch")
        print(k("delete","ns",ns,"--wait=true","--timeout=180s",timeout=190))
    if s["secondary"]:
        addresses=run("docker","exec",s["gateway"],"ip","-4","-o","addr","show","dev",s["device"])
        if s["secondary"]+"/32" in addresses:
            run("docker","exec",s["gateway"],"ip","addr","del",s["secondary"]+"/32","dev",s["device"])
    for name in s["created_targets"]:
        meta=json.loads(run("docker","inspect",name))[0]
        if meta["Config"]["Labels"].get("ckne-egress-owner")!=s["uid"]:
            raise RuntimeError("Docker target ownership mismatch")
        run("docker","rm","-f",name)
    STATE.unlink()
    print("Cleaned up; ready for next question.")

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("action",choices=("setup","check","cleanup","maps"))
    parser.add_argument("question",type=int,choices=range(1,7))
    parser.add_argument("--yes",action="store_true")
    args=parser.parse_args()
    if args.action in ("setup","cleanup") and not args.yes:
        parser.error("Use --yes only on the dedicated disposable Kind cluster.")
    try:
        if args.action=="setup": setup(args.question)
        elif args.action=="check": return check(args.question)
        elif args.action=="maps": print(maps(state()))
        else: cleanup()
        return 0
    except (RuntimeError,subprocess.TimeoutExpired,KeyError,ValueError,StopIteration) as e:
        print("BLOCKED:",e,file=sys.stderr)
        if STATE.exists(): print("State retained; use cleanup --yes before starting another lab.",file=sys.stderr)
        return 2

if __name__=="__main__":
    sys.exit(main())
