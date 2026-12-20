#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
action=${1:-}; id=${2:-}
[[ $id =~ ^(0[1-9]|10)$ ]] || { echo "Usage: bash lab.sh setup|question|check|solution|cleanup|path 01..10"; exit 1; }
# Question/solution reading does not require access to any cluster.
case "$action" in
  question|solution)
    dirs=("$id"-*/)
    [[ ${#dirs[@]} == 1 && -d ${dirs[0]} ]] || { echo "Missing or ambiguous question directory"; exit 1; }
    if [[ $action == question ]]; then cat "${dirs[0]}QUESTION.md"; else cat "${dirs[0]}solution.md"; fi
    exit 0 ;;
esac
source ./activate.sh >/dev/null
ns="ckne-mc-$id"
ans="$MC_STATE/answers/$id.txt"
k() { local ctx=$1; shift; kubectl --kubeconfig "$KUBECONFIG" --context "$ctx" "$@"; }
kn() { local ctx=$1; shift; k "$ctx" -n "$ns" "$@"; }
die() { echo "FAIL: $*" >&2; exit 1; }
assert() { [[ "$1" == "$2" ]] || die "$3 (expected '$2', got '$1')"; }
has() { grep -Fxq "$1" "$ans" || die "Missing answer line: $1"; }
check_identity() {
  assert "$(k "$A" get ns kube-system -o jsonpath='{.metadata.uid}')" "$MC_UID_A" "A cluster identity"
  assert "$(k "$B" get ns kube-system -o jsonpath='{.metadata.uid}')" "$MC_UID_B" "B cluster identity"
  [[ $MC_UID_A != "$MC_UID_B" ]] || die "Contexts are not distinct clusters"
}
owned() { k "$1" get ns "$ns" -o jsonpath='{.metadata.labels.ckne-foundations}' 2>/dev/null; }
make_ns() {
  k "$1" create namespace "$ns"
  k "$1" label namespace "$ns" ckne-foundations=true
}
web() {
  local ctx=$1 name=$2 body=$3
  kn "$ctx" apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $name
spec:
  replicas: 1
  selector:
    matchLabels:
      app: $name
  template:
    metadata:
      labels:
        app: $name
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        command: ["/bin/sh", "-ec"]
        args:
        - |
          printf '%s\\n' '$body' > /usr/share/nginx/html/index.html
          exec nginx -g 'daemon off;'
        ports:
        - containerPort: 80
        readinessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 2
YAML
  kn "$ctx" expose deployment "$name" --port=80 --target-port=80
  kn "$ctx" rollout status deployment/"$name" --timeout=180s
}
probe() {
  kn "$1" run probe --image=busybox:1.36 --restart=Never --command -- sleep 86400
  kn "$1" wait --for=condition=Ready pod/probe --timeout=180s
}
both_web() { web "$A" inventory east; web "$B" inventory west; probe "$A"; probe "$B"; }
body() {
  local ctx=$1 url=$2 value i
  for i in {1..5}; do
    if value=$(kn "$ctx" exec probe -- wget -T 3 -qO- "$url" 2>/dev/null); then printf '%s' "$value"; return 0; fi
    sleep 2
  done
  return 1
}
replicas() { kn "$1" get deploy "$2" -o jsonpath='{.spec.replicas}'; }
svc_ip() { kn "$1" get svc inventory -o jsonpath='{.spec.clusterIP}'; }
nodes_cidr() { k "$1" get nodes -o jsonpath='{range .items[*]}{.spec.podCIDR}{"\n"}{end}' | sort | paste -sd ',' -; }
node_ip() { k "$1" get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'; }
node_port() { kn "$1" get svc inventory -o jsonpath='{.spec.ports[0].nodePort}'; }
answer_needed() { [[ -f "$ans" ]] || die "Write your evidence to $ans"; }
case "$action" in
  path) echo "$ans"; exit 0 ;;
  setup)
    check_identity
    for c in "$A" "$B"; do
      if k "$c" get ns "$ns" >/dev/null 2>&1; then die "$ns already exists in $c; clean up this lab first"; fi
    done
    make_ns "$A"; make_ns "$B"
    rm -f "$ans"
    case "$id" in
      01) ;;
      02) web "$A" inventory east; web "$B" inventory west ;;
      03) web "$A" inventory east; kn "$A" create configmap site --from-literal=region=east ;;
      04|07|08|10) both_web; if [[ $id == 08 ]]; then kn "$B" patch svc inventory --type=merge -p '{"spec":{"type":"NodePort"}}'; fi ;;
      05) both_web; kn "$B" patch svc inventory --type=merge -p '{"spec":{"selector":{"app":"wrong-name"}}}' ;;
      06) kn "$A" create configmap settings --from-literal=mode=active --from-literal=version=v1
          kn "$B" create configmap settings --from-literal=mode=standby --from-literal=version=v0 ;;
      09) ;;
    esac
    echo "Setup complete: namespace $ns in both clusters."
    echo "Evidence file (where requested): $ans"
    ;;
  check)
    check_identity
    for c in "$A" "$B"; do assert "$(owned "$c")" true "Lab namespace ownership ($c)"; done
    case "$id" in
      01)
        answer_needed
        for side in A B; do
          ctx=${!side}
          entry=$(k "$ctx" config view --minify -o jsonpath='{.contexts[0].context.cluster}')
          uid=$(k "$ctx" get ns kube-system -o jsonpath='{.metadata.uid}')
          has "$side context=$ctx"; has "$side cluster=$entry"; has "$side uid=$uid"
        done ;;
      02)
        assert "$(replicas "$A" inventory)" 1 "A replicas"
        assert "$(replicas "$B" inventory)" 3 "B replicas"
        assert "$(kubectl config current-context)" "$A" "Current context"
        kn "$B" rollout status deploy/inventory --timeout=120s ;;
      03)
        assert "$(replicas "$A" inventory)" 1 "A unchanged"
        assert "$(replicas "$B" inventory)" 1 "B inventory"
        assert "$(kn "$A" get cm site -o jsonpath='{.data.region}')" east "A region"
        assert "$(kn "$B" get cm site -o jsonpath='{.data.region}')" west "B region"
        assert "$(kn "$B" get svc inventory -o jsonpath='{.spec.selector.app}')" inventory "B service selector"
        assert "$(kn "$B" get svc inventory -o jsonpath='{.spec.ports[0].port}')" 80 "B service port"
        kn "$B" rollout status deploy/inventory --timeout=120s ;;
      04)
        answer_needed; has "A ip=$(svc_ip "$A")"; has "B ip=$(svc_ip "$B")"
        has "A response=east"; has "B response=west"
        assert "$(body "$A" http://inventory)" east "A local service"; assert "$(body "$B" http://inventory)" west "B local service" ;;
      05)
        assert "$(kn "$B" get svc inventory -o jsonpath='{.spec.selector.app}')" inventory "B selector"
        assert "$(body "$B" http://inventory)" west "B repaired"
        assert "$(body "$A" http://inventory)" east "A unchanged" ;;
      06)
        for c in "$A" "$B"; do
          assert "$(kn "$c" get cm settings -o jsonpath='{.data.mode}')" active "Mode $c"
          assert "$(kn "$c" get cm settings -o jsonpath='{.data.version}')" v2 "Version $c"
        done
        answer_needed; has "contexts=A,B" ;;
      07)
        answer_needed
        assert "$(kn "$A" get svc inventory -o jsonpath='{.spec.type}')" ClusterIP "A unchanged"
        assert "$(kn "$B" get svc inventory -o jsonpath='{.spec.type}')" NodePort "B exposure"
        port=$(node_port "$B"); [[ -n $port ]] || die "Missing NodePort"
        has "B node=$(node_ip "$B")"; has "B nodeport=$port"
        assert "$(body "$B" "http://$(node_ip "$B"):$port")" west "B NodePort response" ;;
      08)
        answer_needed
        assert "$(body "$A" http://inventory)" east "A local response"
        has "local=east"; has "forward=west"
        grep -Eq '^remote-nodeport=(west|blocked)$' "$ans" || die "Record remote-nodeport=west or blocked"
        grep -Eq '^remote-podip=(west|blocked)$' "$ans" || die "Record remote-podip=west or blocked"
        has "mesh=no"
        echo "Remote tests are learner-reported; reachability depends on your underlying network." ;;
      09)
        answer_needed; has "A podCIDRs=$(nodes_cidr "$A")"; has "B podCIDRs=$(nodes_cidr "$B")"
        has "plan=2"; has "reason=non-overlapping" ;;
      10)
        answer_needed; has "primary-before=east"; has "primary-during=unavailable"; has "backup=west"; has "automatic-failover=no"; has "primary-after=east"
        assert "$(replicas "$A" inventory)" 1 "A restored"
        assert "$(replicas "$B" inventory)" 1 "B intact"
        kn "$A" rollout status deploy/inventory --timeout=120s
        assert "$(body "$A" http://inventory)" east "A restored service"; assert "$(body "$B" http://inventory)" west "B service" ;;
    esac
    echo "PASS: lab $id (evidence lines, where requested, are learner-reported)."
    ;;
  cleanup)
    [[ ${3:-} == --yes ]] || die "Use bash lab.sh cleanup $id --yes to remove only owned lab namespaces."
    check_identity
    for c in "$A" "$B"; do
      if k "$c" get ns "$ns" >/dev/null 2>&1; then
        assert "$(owned "$c")" true "Refusing to delete unowned namespace ($c)"
        k "$c" delete ns "$ns" --wait=true --timeout=120s
      fi
    done
    echo "Cleanup complete. Evidence kept until next setup."
    ;;
  *) die "Unknown action: $action" ;;
esac
