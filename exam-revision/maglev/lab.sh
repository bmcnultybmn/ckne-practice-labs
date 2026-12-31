#!/usr/bin/env bash
# Original CKNE practice. Disposable playground only.
set -euo pipefail
action=${1:-}; q=${2:-}
ns=ckne-maglev
case "$q" in 01|02|03|04) ;; *) echo "Usage: bash lab.sh setup|check|maps|cleanup 01|02|03|04 [--yes]"; exit 2;; esac
state=.maglev-state
k() { kubectl "$@"; }
h() { helm "$@" -n kube-system; }
bad() { echo "BLOCKED: $*" >&2; exit 1; }
cluster() { k get ns kube-system -o jsonpath='{.metadata.uid}'; }
nodes() { k get nodes -o json | python3 -c 'import json,sys; print("\n".join(a["address"] for n in json.load(sys.stdin)["items"] for a in n["status"]["addresses"] if a["type"]=="InternalIP" and ":" not in a["address"]))'; }
agents() { k -n kube-system get pods -l k8s-app=cilium -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}'; }
maps() {
  local p
  for p in $(agents); do
    echo "=== $p on $(k -n kube-system get pod "$p" -o jsonpath='{.spec.nodeName}') ==="
    k -n kube-system exec "$p" -c cilium-agent -- cilium-dbg service list
    k -n kube-system exec "$p" -c cilium-agent -- cilium-dbg bpf lb maglev list
  done
}
restart() {
  k -n kube-system rollout restart ds/cilium
  k -n kube-system rollout status ds/cilium --timeout=300s
}
reachable() {
  local ip port="$1"
  for ip in $(nodes); do
    curl --noproxy '*' -fsS --connect-timeout 2 --max-time 5 "http://$ip:$port/" >/dev/null || return 1
  done
}
wait_reachable() {
  local port="$1" i
  for i in $(seq 1 12); do
    if reachable "$port"; then return 0; fi
    sleep 3
  done
  return 1
}
service() {
  local name="$1" port="$2"
  cat <<EOF | k apply -f -
apiVersion: v1
kind: Service
metadata:
  name: $name
  namespace: $ns
spec:
  type: NodePort
  externalTrafficPolicy: Cluster
  selector:
    app: web
  ports:
  - name: http
    port: 80
    targetPort: 80
    nodePort: $port
    protocol: TCP
EOF
}
assert_state() {
  [[ -f "$state" ]] || bad "Run setup first from this directory."
  local saved_cluster saved_q
  read -r saved_cluster saved_q revision version < "$state"
  [[ "$saved_cluster" == "$(cluster)" && "$saved_q" == "$q" ]] || bad "State belongs to a different cluster or question."
}
case "$action" in
setup)
  [[ "${3:-}" == --yes ]] || bad "Disposable cluster only; add --yes."
  for binary in kubectl helm python3 curl; do command -v "$binary" >/dev/null || bad "Missing $binary"; done
  [[ ! -f "$state" ]] || bad "Existing state; clean up first (if old cluster was destroyed, use a fresh directory)."
  if k get namespace "$ns" >/dev/null 2>&1; then bad "Lab namespace already exists; use fresh cluster or clean up first."; fi
  [[ "$(nodes | wc -l)" -ge 2 ]] || bad "Use the two-node Cilium playground."
  k wait node --all --for=condition=Ready --timeout=120s
  kpr=$(k -n kube-system get cm cilium-config -o jsonpath='{.data.kube-proxy-replacement}')
  [[ "$kpr" == true || "$kpr" == strict ]] || bad "Cilium kube-proxy replacement is not enabled. Use a KPR-enabled playground; this setup does not migrate kube-proxy."
  read -r revision version < <(h list -o json | python3 -c 'import json,sys; m=[r for r in json.load(sys.stdin) if r["name"]=="cilium" and r["status"]=="deployed"]; assert len(m)==1,"Expected deployed cilium Helm release"; r=m[0]; print(r["revision"],r["chart"].removeprefix("cilium-"))') || bad "No deployed Cilium Helm release found in kube-system."
  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$ ]] || bad "Cannot determine installed Cilium chart version."
  k get svc -A -o json | python3 -c 'import json,sys; p=[x.get("nodePort") for s in json.load(sys.stdin)["items"] for x in s["spec"].get("ports",[])]; assert 31081 not in p and 31082 not in p,"Lab NodePorts already in use"' || bad "NodePort conflict."
  # Fetch the exact chart before changing any resources.
  mkdir -p .chart
  helm pull oci://quay.io/cilium/charts/cilium --version "$version" --destination .chart || bad "Cannot fetch matching Cilium chart."
  printf '%s %s %s %s\n' "$(cluster)" "$q" "$revision" "$version" > "$state"
  k create namespace "$ns"
  algo=random
  [[ "$q" == 03 || "$q" == 04 ]] && algo=maglev
  h upgrade cilium ".chart/cilium-$version.tgz" --reuse-values \
    --set "loadBalancer.algorithm=$algo" \
    --set bpf.lbAlgorithmAnnotation=false \
    --set maglev.tableSize=16381 \
    --set-string maglev.hashSeed=JLfvgnHc2kaSUFaI --wait --timeout 5m
  restart
  k -n "$ns" create deployment web --image=nginx:alpine --replicas=3
  k -n "$ns" rollout status deployment/web --timeout=300s
  service web 31081
  if [[ "$q" == 02 ]]; then service catalog 31082; fi
  wait_reachable 31081 || bad "Baseline NodePort unreachable on one or more node addresses. Cleanup or use a fresh environment."
  if [[ "$q" == 02 ]]; then wait_reachable 31082 || bad "Catalog baseline unreachable."; fi
  if [[ "$q" == 04 ]]; then
    k -n "$ns" patch svc web --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"app":"missing-web"}}]'
    # Allow endpoint reconciliation before the student begins.
    for i in $(seq 1 20); do
      if [[ "$(k -n "$ns" get endpointslice -l kubernetes.io/service-name=web -o json | python3 -c 'import json,sys; print(sum(len(s.get("endpoints",[])) for s in json.load(sys.stdin)["items"]))')" == 0 ]]; then break; fi
      sleep 1
    done
    if reachable 31081; then bad "Fault injection did not remove connectivity."; fi
  fi
  echo "READY: question $q; namespace $ns; Cilium chart $version; NodePort 31081"
  echo "Node IPs:"; nodes
  echo "Check: bash lab.sh check $q"
  echo "Maps:  bash lab.sh maps $q"
  ;;
maps)
  assert_state
  maps
  ;;
check)
  assert_state
  export Q="$q"
  # Check effective Helm settings and the Service shape; no brittle dependence on map text.
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  h get values cilium -a -o json > "$tmp/values.json"
  k -n "$ns" get svc -o json > "$tmp/services.json"
  k -n "$ns" get endpointslice -o json > "$tmp/endpoints.json"
  k -n "$ns" get deployment web -o json > "$tmp/deployment.json"
  set +e
  python3 - "$tmp" <<'PY'
import os,json,sys
from pathlib import Path
p=Path(sys.argv[1])
q=os.environ["Q"]
def load(name): return json.loads((p/(name+".json")).read_text())
v=load("values"); s={x["metadata"]["name"]:x for x in load("services")["items"]}
e=load("endpoints")["items"]; d=load("deployment")
failed=0
def check(ok, label):
    global failed
    print(("PASS " if ok else "TODO ")+label)
    failed += not ok
lb=v.get("loadBalancer") or {}
check(lb.get("algorithm")==("random" if q=="02" else "maglev"),"Global load balancing algorithm")
check(v.get("kubeProxyReplacement") in (True,"true","strict"),"Kube-proxy replacement maintained")
if q=="02":
    check((v.get("bpf") or {}).get("lbAlgorithmAnnotation") is True,"Per-Service algorithm selection enabled")
    check(s.get("web",{}).get("metadata",{}).get("annotations",{}).get("service.cilium.io/lb-algorithm")=="maglev","Web annotated for Maglev")
    check("catalog" in s and "service.cilium.io/lb-algorithm" not in s["catalog"]["metadata"].get("annotations",{}),"Catalog retains global default")
if q=="03":
    m=v.get("maglev") or {}
    check(str(m.get("tableSize"))=="4093","Lookup table size 4093")
    check(m.get("hashSeed")=="Y2tuZS1tYWdsZXYh","Required shared seed")
for name,port in ([("web",31081),("catalog",31082)] if q=="02" else [("web",31081)]):
    spec=s.get(name,{}).get("spec",{})
    check(spec.get("type")=="NodePort" and spec.get("selector")=={"app":"web"} and spec.get("externalTrafficPolicy")=="Cluster" and any(x.get("port")==80 and x.get("targetPort")==80 and x.get("nodePort")==port for x in spec.get("ports",[])),f"{name}: required Service shape")
    ready={a for sl in e if sl["metadata"]["labels"].get("kubernetes.io/service-name")==name for ep in sl.get("endpoints",[]) if ep.get("conditions",{}).get("ready") is True for a in ep["addresses"]}
    check(len(ready)==(2 if q=="04" else 3),f"{name}: expected ready endpoints")
if q=="04":
    check(d["spec"].get("replicas")==2 and d["status"].get("readyReplicas")==2,"Two ready deployment replicas")
    for f in ("before.txt","after.txt","answer.txt"):
        check(Path(f).is_file() and Path(f).stat().st_size>0,f"Evidence {f} exists (review contents manually)")
sys.exit(bool(failed))
PY
  errors=$?
  set -e
  if k -n kube-system rollout status ds/cilium --timeout=60s; then echo "PASS Cilium agents ready"; else echo "TODO Cilium agents not ready"; errors=1; fi
  if reachable 31081; then echo "PASS Web NodePort connectivity"; else echo "TODO Web NodePort connectivity"; errors=1; fi
  if [[ "$q" == 02 ]]; then
    if reachable 31082; then echo "PASS Catalog NodePort connectivity"; else echo "TODO Catalog NodePort connectivity"; errors=1; fi
  fi
  echo "MANUAL: bash lab.sh maps $q; correlate NodePort service IDs to Maglev entries on each agent. For Q04 review the evidence and explanation."
  exit "$errors"
  ;;
cleanup)
  [[ "${3:-}" == --yes ]] || bad "Add --yes to restore the previous Helm revision."
  assert_state
  k delete ns "$ns" --ignore-not-found --wait=true --timeout=180s
  h rollback cilium "$revision" --wait --timeout 5m
  restart
  rm -f "$state"
  echo "Original Helm revision restored; lab namespace removed."
  ;;
*) bad "Unknown action";;
esac
