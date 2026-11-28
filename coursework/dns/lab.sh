#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ns=ckne-dns
other=ckne-dns-other
owner=ckne-dns-coursework
k(){ kubectl -n "$ns" "$@"; }
o(){ kubectl -n "$other" "$@"; }
die(){ printf 'BLOCKED — %s\n' "$*" >&2; exit 2; }
yes(){ [[ ${1:-} == --yes ]] || die "Use --yes only on a disposable training cluster."; }
valid(){ [[ ${1:-} =~ ^D(0[1-9]|1[0-2])$ ]] || die "Choose D01–D12."; }
eq(){ [[ "$1" == "$2" ]] || { printf '  expected %s; got %s\n' "$2" "$1"; return 1; }; }
expect(){ local a; [[ -n "$1" ]] || return 42; read -r -p "$2: " a || return 42; eq "$a" "$1"; }
owned(){
  local n="$1" actual
  if kubectl get ns "$n" >/dev/null 2>&1; then
    actual=$(kubectl get ns "$n" -o jsonpath='{.metadata.labels.ckne-course-owner}')
    [[ "$actual" == "$owner" ]] || die "Namespace $n exists without coursework owner label; refusing to change it."
  fi
}
make_ns(){ owned "$1"; kubectl create ns "$1"; kubectl label ns "$1" "ckne-course-owner=$owner"; }
drop_ns(){ owned "$1"; kubectl delete ns "$1" --ignore-not-found --wait=true --timeout=120s; }
cleanup(){ owned "$ns"; owned "$other"; drop_ns "$ns"; drop_ns "$other"; }
current(){ kubectl get ns "$ns" -o jsonpath='{.metadata.annotations.ckne-course/id}' 2>/dev/null || true; }
resolver_ip(){ k exec deploy/client -- cat /etc/resolv.conf | awk '/^nameserver / {print $2; exit}'; }
detect_domain(){ k exec peer -- cat /etc/resolv.conf | awk '/^search / {for(i=2;i<=NF;i++) if($i ~ /^ckne-dns[.]svc[.]/) {sub(/^ckne-dns[.]svc[.]/,"",$i); print $i; exit}}'; }
svc_ip(){ k get svc "$1" -o jsonpath='{.spec.clusterIP}'; }
pod_ip(){ k get pod -l app=web -o jsonpath='{.items[0].status.podIP}'; }
dig_client(){ k exec deploy/client -- dig +time=2 +tries=1 "$@"; }
resolves(){ local a; [[ -n "$2" ]] || return 1; a=$(dig_client +search +short "$1" A) || return 1; grep -Fx "$2" <<<"$a" >/dev/null; }
dns_ok(){ resolves web "$(svc_ip web)"; }
http_ok(){ k exec deploy/client -- curl -fsS --max-time 6 http://web >/dev/null; }
service_ok(){ eq "$(k get svc web -o jsonpath='{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}')" ClusterIP:80:80:web; }
ready_eps(){ k get endpointslice -l kubernetes.io/service-name=web -o json | python3 -c 'import json,sys; sys.exit(not any(e.get("conditions",{}).get("ready") for s in json.load(sys.stdin)["items"] for e in s["endpoints"]))'; }
custom_resolves(){ local ip out; ip=$(svc_ip custom-dns) || return 1; [[ -n "$ip" && -n "$2" ]] || return 1; out=$(dig_client "@$ip" +short "$1" A) || return 1; grep -Fx "$2" <<<"$out" >/dev/null; }
fixture(){
  make_ns "$ns"
  k create deploy web --image=nginx:1.27
  k expose deploy web --port=80 --target-port=80
  k create deploy client --image=nicolaka/netshoot:v0.13 -- sleep 36000
  k patch deploy client --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"role":"client"}}}}}'
  k run peer --image=nicolaka/netshoot:v0.13 --restart=Never --command -- sleep 36000
  k rollout status deploy/web --timeout=180s
  k rollout status deploy/client --timeout=180s
  k wait --for=condition=Ready pod/peer --timeout=180s
  domain=$(detect_domain)
  [[ -n "$domain" ]] || die "Could not detect cluster domain from peer resolv.conf."
  dns_ok || die "Baseline DNS is not healthy; inspect the playground before proceeding."
  http_ok || die "Baseline HTTP is not healthy; inspect the playground before proceeding."
}
create_remote(){
  make_ns "$other"
  o create deployment remote --image=nginx:1.27
  o expose deploy remote --port=80 --target-port=80
  o rollout status deploy/remote --timeout=180s
}
break_client_dns(){
  k patch deploy client --type=merge -p '{"spec":{"template":{"spec":{"dnsPolicy":"None","dnsConfig":{"nameservers":["192.0.2.53"]}}}}}'
  k rollout status deploy/client --timeout=180s
}
custom_dns(){
  local upstream image
  upstream=$(kubectl -n kube-system get svc kube-dns -o jsonpath='{.spec.clusterIP}')
  image=$(kubectl -n kube-system get deploy coredns -o jsonpath='{.spec.template.spec.containers[0].image}')
  [[ -n "$upstream" && -n "$image" ]] || die "Could not discover existing CoreDNS image and Service IP."
  if [[ $1 == broken ]]; then upstream="$upstream:54"; fi
  k create cm custom-dns --from-literal="Corefile=.:1053 {
    errors
    log
    forward . $upstream
}"
  cat <<YAML | k apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: custom-dns
spec:
  replicas: 1
  selector:
    matchLabels:
      app: custom-dns
  template:
    metadata:
      labels:
        app: custom-dns
    spec:
      containers:
      - name: coredns
        image: $image
        args: ["-conf", "/etc/coredns/Corefile"]
        ports:
        - containerPort: 1053
          protocol: UDP
        - containerPort: 1053
          protocol: TCP
        volumeMounts:
        - name: config
          mountPath: /etc/coredns
      volumes:
      - name: config
        configMap:
          name: custom-dns
---
apiVersion: v1
kind: Service
metadata:
  name: custom-dns
spec:
  selector:
    app: custom-dns
  ports:
  - name: dns-udp
    port: 53
    targetPort: 1053
    protocol: UDP
  - name: dns-tcp
    port: 53
    targetPort: 1053
    protocol: TCP
YAML
  k rollout status deploy/custom-dns --timeout=180s
}
start(){
  local id=$1 old
  valid "$id"; yes "${2:-}"
  kubectl config current-context
  kubectl wait --for=condition=Ready node --all --timeout=120s
  owned "$ns"; owned "$other"
  old=$(current)
  if [[ "$old" == "$id" && ${3:-} != reset ]]; then echo "$id already active; use reset to restart."; return; fi
  cleanup
  fixture
  source "labs/$id/spec.sh"
  prepare
  kubectl annotate ns "$ns" "ckne-course/id=$id" --overwrite
  echo "Ready: $id. Run ./coursework/dns/lab.sh $id"
}
run_checks(){
  local id=$1 passed=0 total=0 blocked=0 rc
  valid "$id"; owned "$ns"; [[ $(current) == "$id" ]] || die "Start $id first."
  domain=$(detect_domain)
  [[ -n "$domain" ]] || die "Peer's cluster DNS search domain missing."
  source "labs/$id/spec.sh"
  criterion(){
    local label=$1; total=$((total+1)); rc=0
    (eval "$2") || rc=$?
    case "$rc" in 0) echo "PASS — $label"; passed=$((passed+1));; 42) echo "BLOCKED — $label"; blocked=$((blocked+1));; *) echo "TODO — $label";; esac
  }
  evaluate
  echo "Completed: $passed/$total | Blocked: $blocked"
  [[ $passed == "$total" ]]
}
case "${1:-}" in
  start) start "${2:-}" "${3:-}";;
  reset) start "${2:-}" "${3:-}" reset;;
  cleanup) yes "${2:-}"; kubectl config current-context; cleanup;;
  check) run_checks "${2:-}";;
  list) cat README.md;;
  hint|solution) valid "${2:-}"; cat "labs/$2/$1.md";;
  *) valid "${1:-}"; cat "labs/$1/README.md";;
esac
