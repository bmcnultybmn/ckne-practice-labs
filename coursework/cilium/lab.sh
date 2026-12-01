#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root=$(pwd)
work="$root/.work"
ns=ckne-course
k(){ kubectl -n "$ns" "$@"; }
die(){ echo "BLOCKED — $*" >&2; exit 2; }
ctx(){
  local actual
  actual=$(kubectl config current-context) || die "No Kubernetes context."
  if [[ "$actual" != kind-ckne-cilium ]]; then
    [[ -n "${CKNE_COURSE_CONTEXT:-}" && "$actual" == "$CKNE_COURSE_CONTEXT" ]] || die "For an existing disposable Cilium playground, export CKNE_COURSE_CONTEXT=\$(kubectl config current-context). See coursework/cilium/README.md."
  fi
  kubectl -n kube-system get ds cilium >/dev/null || die "This context does not have the expected Cilium DaemonSet."
}
owned(){
  local label current_id
  if kubectl get ns "$ns" >/dev/null 2>&1; then
    label=$(kubectl get ns "$ns" -o jsonpath='{.metadata.labels.ckne-course-owner}')
    if [[ "$label" != cilium-coursework ]]; then
      # Keep backward compatibility with previously created coursework on our named Kind cluster only.
      current_id=$(current)
      [[ $(kubectl config current-context) == kind-ckne-cilium && "$current_id" =~ ^(F(0[1-9]|[1-4][0-9]|50)|E(0[1-9]|1[0-9]|20)|incomplete)$ ]] || die "Namespace $ns exists but is not marked as owned by this coursework. Refusing to change it."
    fi
  fi
}
yes(){ [[ ${1:-} == --yes ]] || die "Pass --yes for this disposable cluster."; }
valid(){ [[ ${1:-} =~ ^(F(0[1-9]|[1-4][0-9]|50)|E(0[1-9]|1[0-9]|20))$ ]] || die "Choose F01–F50 or E01–E20."; }
pod_name(){ if [[ $1 == web ]]; then k get pod -l app=web -o jsonpath='{.items[0].metadata.name}'; else echo "$1"; fi; }
pod_ip(){ k get pod "$(pod_name "$1")" -o jsonpath='{.status.podIP}'; }
pod_node(){ k get pod "$(pod_name "$1")" -o jsonpath='{.spec.nodeName}'; }
agent_name(){ kubectl -n kube-system get pods -l k8s-app=cilium --field-selector="spec.nodeName=$(pod_node "$1"),status.phase=Running" -o jsonpath='{.items[0].metadata.name}'; }
agent(){ local p; p=$(agent_name "$1"); shift; [[ -n $p ]] || return 42; kubectl -n kube-system exec "$p" -c cilium-agent -- "$@"; }
eq(){ [[ "$1" == "$2" ]] || { printf '  expected %s; got %s\n' "$2" "$1"; return 1; }; }
expect(){ local answer; [[ -n "$1" ]] || { echo "  Cluster value unavailable"; return 42; }; read -r -p "$2: " answer || return 42; eq "$answer" "$1"; }
absent(){ local v; v=$(k get "$@" --ignore-not-found -o name) || return 42; [[ -z $v ]]; }
status(){ k exec "$1" -- curl -sS --connect-timeout 3 --max-time 6 -o /dev/null -w '%{http_code}' "$2"; }
http_is(){ local v; v=$(status "$1" "$2") || return 1; eq "$v" "$3"; }
blocked(){ local rc=0 out; out=$(k exec "$1" -- curl -sS --connect-timeout 3 --max-time 5 "$2" 2>&1) || rc=$?; [[ $rc == 28 || $out == *"exit code 28"* ]]; }
dns_resolves(){ local out; out=$(k exec "$1" -- curl -sv --max-time 4 http://web 2>&1) || true; grep -Eq 'Trying|resolved' <<<"$out"; }
generate(){ k exec "$1" -- curl -sS --max-time 5 http://web >/dev/null 2>&1 || true; sleep 1; }
observe_from(){ local p=$1; shift; agent "$p" hubble observe --last 100 "$@"; }
observe(){ observe_from allowed "$@"; }
route_accepted(){ k get httproute "$1" -o json | python3 -c 'import json,sys; sys.exit(not any(c["type"]=="Accepted" and c["status"]=="True" for p in json.load(sys.stdin).get("status",{}).get("parents",[]) for c in p.get("conditions",[])))'; }
ready_eps(){ k get endpointslice -l "kubernetes.io/service-name=$1" -o json | python3 -c 'import json,sys; sys.exit(not any(e.get("conditions",{}).get("ready") for s in json.load(sys.stdin)["items"] for e in s["endpoints"]))'; }
tls_http(){ local ip; ip=$(k get svc cilium-gateway-secure -o jsonpath='{.spec.clusterIP}') || return 1; k exec allowed -- curl -kfsS --max-time 6 --resolve "web.ckne.test:443:$ip" https://web.ckne.test >/dev/null; }
metric_answer(){ local metric; read -r -p 'Metric name: ' metric || return 42; [[ $metric =~ ^cilium_[a-zA-Z0-9_]+$ ]] || return 1; [[ -s "$work/metrics.txt" ]] || { echo "  Save the agent scrape to coursework/cilium/.work/metrics.txt first."; return 42; }; grep -Eq "^${metric}([ {]|$)" "$work/metrics.txt"; }
saved_counter(){ local metric; read -r -p 'Counter name: ' metric || return 42; [[ $metric =~ ^cilium_[a-zA-Z0-9_]+$ ]] || return 1; grep -Fxq "# TYPE $metric counter" "$work/metrics.txt"; }
current(){ k get ns "$ns" -o jsonpath='{.metadata.annotations.ckne-course/id}' 2>/dev/null || true; }
fixture(){
  kubectl create ns "$ns" --dry-run=client -o yaml | kubectl apply -f -
  kubectl label ns "$ns" ckne-course-owner=cilium-coursework --overwrite
  k create deploy web --image=nginx:1.27
  k expose deploy web --port=80 --target-port=80
  k rollout status deploy/web --timeout=180s
  local p
  for p in allowed denied; do
    k run "$p" --image=curlimages/curl:8.12.1 --labels="role=$p" --restart=Never --command -- sleep 36000
    k wait --for=condition=Ready "pod/$p" --timeout=180s
  done
}
drop_ns(){ owned; kubectl delete ns "$ns" --ignore-not-found --wait=true --timeout=120s; }
feature_preflight(){
  case "$1" in
    F3[5-9]|F4[01]|E10|E11)
      local p pods
      pods=$(kubectl -n kube-system get pods -l k8s-app=cilium -o name) || die "Cannot list Cilium agents."
      [[ -n $pods ]] || die "No Cilium agents."
      while IFS= read -r p; do
        kubectl -n kube-system exec "$p" -c cilium-agent -- hubble status >/dev/null || die "Hubble unavailable on $p. On disposable Killercoda, source environments/killercoda/cilium-full.sh --yes from repository root."
      done <<<"$pods"
      ;;
    F4[2-6]|E1[2-5])
      kubectl get gatewayclass cilium >/dev/null || die "GatewayClass cilium missing. On disposable Killercoda, source environments/killercoda/cilium-full.sh --yes from repository root."
      kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=45s || die "GatewayClass cilium not accepted."
      ;;
    F47|E18)
      [[ -n $(kubectl -n kube-system get cm cilium-config -o jsonpath='{.data.prometheus-serve-addr}') ]] || die "Agent metrics not configured. On disposable Killercoda, source environments/killercoda/cilium-full.sh --yes from repository root."
      ;;
  esac
}
start(){
  local id=$1 old oldmode
  ctx; valid "$id"; yes "${2:-}"; owned
  feature_preflight "$id"
  source "labs/$id/spec.sh"
  old=$(current)
  if [[ $old == "$id" && ${3:-} != reset ]]; then echo "Already active: $id. Use reset to restart."; return; fi
  kubectl -n kube-system rollout status ds/cilium --timeout=120s
  kubectl wait --for=condition=Ready node --all --timeout=120s
  if [[ -n "$old" && -f "labs/$old/spec.sh" ]]; then oldmode=$(grep '^mode=' "labs/$old/spec.sh" | cut -d= -f2); else oldmode=unknown; fi
  if [[ "$oldmode" != read || ${3:-} == reset ]]; then drop_ns; fixture; fi
  kubectl label ns "$ns" ckne-course-owner=cilium-coursework --overwrite
  mkdir -p "$work"
  rm -f "$work/flows.txt" "$work/metrics.txt"
  kubectl annotate ns "$ns" "ckne-course/id=incomplete" --overwrite
  prepare
  kubectl annotate ns "$ns" "ckne-course/id=$id" --overwrite
  echo "Ready: $id. Show question with ./coursework/cilium/lab.sh $id"
}
run_checks(){
  local id=$1
  ctx; valid "$id"; owned
  [[ $(current) == "$id" ]] || die "Start this lab first: ./coursework/cilium/lab.sh start $id --yes"
  source "labs/$id/spec.sh"
  local passed=0 total=0 pending=0 rc
  criterion(){
    local label=$1; shift; total=$((total+1)); rc=0
    # Each check has its own shell scope; continue after failures.
    ( eval "$1" ) || rc=$?
    if ((rc==0)); then echo "PASS — $label"; passed=$((passed+1)); elif ((rc==42)); then echo "BLOCKED — $label"; pending=$((pending+1)); else echo "TODO — $label"; fi
  }
  evaluate
  echo "Completed: $passed/$total | Blocked: $pending"
  [[ $passed == "$total" ]]
}
case "${1:-}" in
  start) start "${2:-}" "${3:-}";;
  reset) start "${2:-}" "${3:-}" reset;;
  cleanup) ctx; yes "${2:-}"; drop_ns;;
  check) run_checks "${2:-}";;
  agent) ctx; shift; agent "$@";;
  list) cat README.md;;
  hint|solution) valid "${2:-}"; cat "labs/$2/$1.md";;
  *) valid "${1:-}"; cat "labs/$1/README.md";;
esac
