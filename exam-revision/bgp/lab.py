#!/usr/bin/env python3
"""Disposable CKNE BGP lab. Uses a dedicated FRR RIB, not the host routing table."""
import argparse, ipaddress, json, os, pathlib, re, subprocess, sys, time
NS="ckne-bgp"
ROUTER="ckne-bgp-router"
PEER="ckne-bgp-peer"
ADV="ckne-bgp-adv"
POOL="ckne-bgp-pool"
PORT=1179
IMAGE="quay.io/frrouting/frr:10.7.1"
PUBLIC="198.18.42.10"
PRIVATE="198.18.42.11"
ROOT=pathlib.Path.cwd()
def run(*args, data=None, check=True):
    p=subprocess.run(args,input=data,text=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=180)
    if check and p.returncode:
        raise RuntimeError(" ".join(args)+": "+p.stderr.strip())
    return p
def k(*args, **kw): return run("kubectl",*args,**kw).stdout
def get(*args): return json.loads(k("get",*args,"-o","json"))
def apply(*objects):
    k("apply","-f","-",data=json.dumps({"apiVersion":"v1","kind":"List","items":list(objects)}))
def cr(kind,name,spec,labels=None):
    return {"apiVersion":"cilium.io/v2","kind":kind,"metadata":{"name":name,**({"labels":labels} if labels else {})},"spec":spec}
def obj(kind,name,spec=None,labels=None):
    return {"apiVersion":"apps/v1" if kind=="Deployment" else "v1","kind":kind,"metadata":{"name":name,"namespace":NS,**({"labels":labels} if labels else {})},**({"spec":spec} if spec is not None else {})}
def cfg(e,asn=65000):
    return cr("CiliumBGPClusterConfig",ROUTER,{"nodeSelector":{"matchLabels":{"kubernetes.io/hostname":e["hostname"]}},"bgpInstances":[{"name":"edge","localASN":65001,"peers":[{"name":"frr","peerAddress":e["routerIP"],"peerASN":asn,"peerConfigRef":{"name":PEER}}]}]})
def peer(e):
    return cr("CiliumBGPPeerConfig",PEER,{"transport":{"peerPort":e["routerPort"]},"ebgpMultihop":3,"families":[{"afi":"ipv4","safi":"unicast","advertisements":{"matchLabels":{"advertise":"ckne-bgp"}}}]})
def adv(exposure=None,pod=False):
    selector={"lab":NS}
    if exposure: selector["exposure"]=exposure
    entries=[{"advertisementType":"Service","service":{"addresses":["LoadBalancerIP"]},"selector":{"matchLabels":selector}}]
    if pod: entries.append({"advertisementType":"PodCIDR"})
    return cr("CiliumBGPAdvertisement",ADV,{"advertisements":entries},{"advertise":"ckne-bgp"})
def frr(command): return run("docker","exec",ROUTER,"vtysh","-c",command).stdout
def wait_for(fn,seconds=90):
    end=time.monotonic()+seconds
    while time.monotonic()<end:
        try:
            if fn(): return True
        except (RuntimeError, ValueError, KeyError): pass
        time.sleep(3)
    return False
def established(e):
    data=json.loads(frr("show bgp ipv4 unicast summary json"))
    return data.get("ipv4Unicast",{}).get("peers",{}).get(e["bgpSourceIP"],{}).get("state","").lower()=="established"
def routes():
    return set(json.loads(frr("show bgp ipv4 unicast json")).get("routes",{}))
def ip_of(n):
    return next(x["address"] for x in n["status"]["addresses"] if x["type"]=="InternalIP" and ":" not in x["address"])
def discover():
    nodes=get("nodes")["items"]
    cp=next((n for n in nodes if "node-role.kubernetes.io/control-plane" in n["metadata"]["labels"] or "node-role.kubernetes.io/master" in n["metadata"]["labels"] or n["metadata"]["name"]=="controlplane"),None)
    if cp is None: raise RuntimeError("Cannot identify controlplane. Run kubectl get nodes --show-labels.")
    worker=next((n for n in nodes if n["metadata"]["name"]!=cp["metadata"]["name"]),None)
    single=worker is None
    if single: worker=cp
    name=worker["metadata"]["name"]
    podcidrs=get("ciliumnode",name)["spec"].get("ipam",{}).get("podCIDRs",[]) or worker["spec"].get("podCIDRs",[]) or [worker["spec"].get("podCIDR","")]
    podcidr=next((x for x in podcidrs if x and ipaddress.ip_network(x).version==4),None)
    if not podcidr: raise RuntimeError("No IPv4 PodCIDR for selected node; inspect kubectl get ciliumnode -o yaml.")
    return {"singleNode":single,"node":name,"hostname":worker["metadata"]["labels"]["kubernetes.io/hostname"],"nodeIP":ip_of(worker),"bgpSourceIP":ip_of(worker),"routerIP":ip_of(cp),"routerPort":179 if single else PORT,"localASN":65001,"peerASN":65000,"publicVIP":PUBLIC,"privateVIP":PRIVATE,"nodePodCIDR":podcidr}
def start_router(e):
    d=ROOT/"router-config"; d.mkdir(exist_ok=True)
    # Prefer the playground\'s installed FRR image to avoid a new pull.
    images=run("docker","ps","--format","{{.Image}}").stdout.splitlines()
    image=next((x for x in images if "frr" in x.lower()),IMAGE)
    netargs=[]
    if e["singleNode"]:
        network="ckne-bgp-net"
        run("docker","network","create",network)
        n=json.loads(run("docker","network","inspect",network).stdout)[0]
        e["bgpSourceIP"]=next(c["Gateway"] for c in (n["IPAM"]["Config"] or []) if c.get("Gateway") and ":" not in c["Gateway"])
        netargs=["--network",network]
    else:
        netargs=["-p",f"{e['routerIP']}:{PORT}:179"]
    daemons=run("docker","run","--rm","--entrypoint","cat",image,"/etc/frr/daemons").stdout
    daemons,n=re.subn(r"(?m)^bgpd=no\s*$","bgpd=yes",daemons)
    if not n and "bgpd=yes" not in daemons: raise RuntimeError("FRR image does not have a bgpd daemon option")
    (d/"daemons").write_text(daemons)
    (d/"vtysh.conf").write_text("service integrated-vtysh-config\n")
    (d/"frr.conf").write_text(f"""frr defaults traditional
hostname ckne-bgp-router
log stdout
router bgp 65000
 bgp router-id 192.0.2.1
 no bgp ebgp-requires-policy
 neighbor {e['bgpSourceIP']} remote-as 65001
 neighbor {e['bgpSourceIP']} ebgp-multihop 3
 neighbor {e['bgpSourceIP']} passive
 address-family ipv4 unicast
  neighbor {e['bgpSourceIP']} activate
 exit-address-family
!
""")
    for p in d.iterdir(): p.chmod(0o644)
    run("docker","run","-d","--name",ROUTER,"--label","ckne-bgp=true","--cap-add","NET_ADMIN","--cap-add","NET_RAW","--cap-add","SYS_ADMIN",*netargs,*[a for p in d.iterdir() for a in ("-v",f"{p}:/etc/frr/{p.name}:ro")],image)
    if e["singleNode"]:
        info=json.loads(run("docker","inspect",ROUTER).stdout)[0]
        e["routerIP"]=info["NetworkSettings"]["Networks"]["ckne-bgp-net"]["IPAddress"]
        if not e["routerIP"]: raise RuntimeError("FRR container has no bridge IPv4 address")
    if not wait_for(lambda: "router bgp 65000" in frr("show running-config"),45):
        raise RuntimeError("FRR did not start. Inspect docker logs "+ROUTER)
def setup(q):
    cm=get("cm","cilium-config","-n","kube-system")["data"]
    if cm.get("enable-bgp-control-plane")!="true":
        raise RuntimeError("BGP disabled; open Playground Cilium BGP and wait for startup.")
    if get("ciliumbgpclusterconfigs")["items"]:
        raise RuntimeError("Existing BGP ClusterConfigs. Use a fresh playground; do not overwrite unrelated peers.")
    if run("kubectl","get","ns",NS,check=False).returncode==0 or run("docker","inspect",ROUTER,check=False).returncode==0:
        raise RuntimeError("Lab already exists; use a fresh playground.")
    e=discover()
    print("Starting isolated FRR router...",flush=True)
    start_router(e)
    # Persist actual router address and port after starting the container.
    (ROOT/"environment.json").write_text(json.dumps(e,indent=2)+"\n")
    print(json.dumps(e,indent=2),flush=True)
    k("create","namespace",NS)
    apply(cr("CiliumLoadBalancerIPPool",POOL,{"blocks":[{"start":PUBLIC,"stop":"198.18.42.19"}],"serviceSelector":{"matchLabels":{"lab":NS}}}))
    apply(obj("Deployment","web",{"replicas":1,"selector":{"matchLabels":{"app":"web"}},"template":{"metadata":{"labels":{"app":"web"}},"spec":{"nodeSelector":{"kubernetes.io/hostname":e["hostname"]},"tolerations":[{"key":"node-role.kubernetes.io/control-plane","operator":"Exists"},{"key":"node-role.kubernetes.io/master","operator":"Exists"}],"containers":[{"name":"web","image":"nginx:alpine","ports":[{"containerPort":80}]}]}}}))
    for name,address in [("public",PUBLIC),("private",PRIVATE)]:
        svc=obj("Service",name,{"type":"LoadBalancer","loadBalancerClass":"io.cilium/bgp-control-plane","externalTrafficPolicy":"Cluster","selector":{"app":"web"},"ports":[{"port":80,"targetPort":80}]},{"lab":NS,"exposure":name})
        svc["metadata"]["annotations"]={"lbipam.cilium.io/ips":address}
        apply(svc)
    k("-n",NS,"rollout","status","deploy/web","--timeout=120s")
    def vip(name):
        return (get("svc",name,"-n",NS).get("status",{}).get("loadBalancer",{}).get("ingress") or [{}])[0].get("ip")
    if not wait_for(lambda: vip("public")==PUBLIC and vip("private")==PRIVATE,60):
        raise RuntimeError("VIP allocation failed; inspect kubectl -n ckne-bgp get svc -o wide and CiliumLoadBalancerIPPool.")
    if q=="02":
        apply(cfg(e),peer(e),adv("private"))
        if not wait_for(lambda: established(e) and PRIVATE+"/32" in routes(),120):
            raise RuntimeError("Initial BGP session/private route not ready; inspect cilium bgp peers and docker logs "+ROUTER)
    if q=="03": apply(cfg(e,65099),peer(e),adv())
    (ROOT/"question.txt").write_text("Question "+q+"; see QUESTION.md on GitHub.\n")
    print("READY. Actual addresses in environment.json. Start the question timer now.")
def check(q,e):
    if not wait_for(lambda: established(e),35):
        print("TODO Peering: FRR session is not Established.")
    else: print("PASS Peering: FRR session Established.")
    pub=PUBLIC+"/32"; priv=PRIVATE+"/32"; pod=e["nodePodCIDR"]
    expected={pub,pod} if q=="03" else {pub}
    wait_for(lambda: routes()==expected,35)
    observed=routes()
    ok=established(e)
    print("FRR received:",", ".join(sorted(observed)) or "(none)")
    print("Expected:",", ".join(sorted(expected)))
    print("PASS Exact expected prefixes" if observed==expected else "TODO Prefix set (missing or unexpected routes)")
    print("PASS Private VIP not advertised" if priv not in observed else "TODO Private VIP is advertised")
    # Also verify node scope, not just router visibility.
    configs=get("ciliumbgpclusterconfigs")["items"]
    nodeconfigs=get("ciliumbgpnodeconfigs")["items"]
    scoped=len(configs)==1 and {n["metadata"]["name"] for n in nodeconfigs}=={e["node"]}
    print("PASS Selected node only" if scoped else "TODO Node scope: inspect CiliumBGPNodeConfig")
    return 0 if ok and observed==expected and scoped else 1
def main():
    p=argparse.ArgumentParser()
    p.add_argument("action",choices=["setup","check","routes"])
    p.add_argument("question",choices=["01","02","03"])
    p.add_argument("--yes",action="store_true")
    a=p.parse_args()
    if a.action=="setup":
        if not a.yes: p.error("Setup requires --yes on a fresh disposable playground")
        setup(a.question); return 0
    e=json.loads((ROOT/"environment.json").read_text())
    if a.action=="routes":
        print(frr("show bgp ipv4 unicast summary"))
        print(frr("show bgp ipv4 unicast")); return 0
    return check(a.question,e)
if __name__=="__main__":
    try: sys.exit(main())
    except (RuntimeError,ValueError,KeyError,StopIteration,IndexError,subprocess.TimeoutExpired,OSError) as exc:
        print("BLOCKED:",str(exc) or type(exc).__name__,file=sys.stderr); sys.exit(2)
