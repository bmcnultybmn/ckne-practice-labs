#!/usr/bin/env bash
# Guided mini-labs. Requires an existing dedicated Cilium practice cluster.
set -euo pipefail
cd "$(dirname "$0")"
ns=ckne-mini
k() { kubectl -n "$ns" "$@"; }
die() { printf '%s\n' "$*" >&2; exit 2; }
context() {
  local ctx
  ctx=$(kubectl config current-context) || die "No Kubernetes context"
  case "$ctx" in kind-ckne-cilium|kind-ckne-bare) ;; *) die "Expected a dedicated Kind Cilium lab context; got $ctx. See cilium-labs/README.md.";; esac
}
require_yes() { [[ ${1:-} == --yes ]] || die "Use --yes only on your disposable cluster."; }
start() {
  context
  kubectl -n kube-system rollout status ds/cilium --timeout=120s
  kubectl wait --for=condition=Ready node --all --timeout=120s
  kubectl create ns "$ns" --dry-run=client -o yaml | kubectl apply -f -
  if ! k get deployment web >/dev/null 2>&1; then
    k create deployment web --image=nginx:1.27
  fi
  k rollout status deployment/web --timeout=180s
  local client
  for client in allowed denied; do
    if ! k get pod "$client" >/dev/null 2>&1; then
      k run "$client" --image=curlimages/curl:8.12.1 --labels="role=$client" --restart=Never --command -- sleep 36000
    fi
    k wait --for=condition=Ready "pod/$client" --timeout=180s
  done
  echo "Ready. Run ./cilium-labs/lab.sh 01 from the repository root."
}
pass() { printf 'PASS — %s\n' "$1"; }
todo() { printf 'TODO — %s\n' "$1"; return 1; }
ask() {
  if [[ -z "${answer:-}" ]]; then
    read -r -p 'Your answer: ' answer || die "Enter an answer or pass one after the lab number."
  fi
}
match() {
  ask
  [[ -n "$1" ]] || die "Expected cluster value is missing. Check the setup."
  if [[ "$answer" == "$1" ]]; then pass "$2"; else todo "$3"; fi
}
check() {
  context
  k get ns "$ns" >/dev/null 2>&1 || die "Run ./cilium-labs/lab.sh start --yes first."
  local id=$1 expected node status output rc
  answer=${2:-}
  case "$id" in
    01)
      expected=$(kubectl -n kube-system get ds cilium -o jsonpath='{.metadata.namespace}')
      match "$expected" "Found the Cilium namespace." "Look for the cilium DaemonSet in kubectl get ds -A."
      ;;
    02)
      expected=$(kubectl -n kube-system get ds cilium -o jsonpath='{.status.numberReady}')
      match "$expected" "Ready agent count correct." "Read READY in the DaemonSet output."
      ;;
    03)
      ask
      output=$(kubectl -n kube-system get pods -l k8s-app=cilium --field-selector=status.phase=Running -o custom-columns=NAME:.metadata.name --no-headers)
      if grep -Fxq -- "$answer" <<< "$output"; then pass "That is a running Cilium agent."; else todo "Choose a running Cilium agent pod name."; fi
      ;;
    04)
      expected=$(kubectl -n kube-system get cm cilium-config -o jsonpath='{.data.ipam}')
      match "$expected" "IPAM mode correct." "Inspect the ipam field in cilium-config."
      ;;
    05)
      expected=$(kubectl -n kube-system get cm cilium-config -o jsonpath='{.data.kube-proxy-replacement}')
      match "$expected" "Replacement setting correct." "Read the kube-proxy-replacement value."
      ;;
    06)
      expected=$(k get pod -l app=web -o jsonpath='{.items[0].status.podIP}')
      match "$expected" "Web pod address correct." "Use the IP column, not NODE."
      ;;
    07)
      node=$(k get pod -l app=web -o jsonpath='{.items[0].spec.nodeName}')
      expected=$(kubectl get node "$node" -o jsonpath='{.spec.podCIDR}')
      match "$expected" "Scheduled node CIDR correct." "Match the web pod's node to its podCIDR."
      ;;
    08)
      expected=$(k get svc web -o jsonpath='{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}' 2>/dev/null || true)
      if [[ "$expected" == "ClusterIP:80:80:web" ]]; then pass "Service type, port, target port and selector correct."; else todo "Create Service web selecting app=web, port 80 -> 80."; fi
      ;;
    09)
      expected=$(k exec allowed -- curl -sS --max-time 5 -o /dev/null -w '%{http_code}' http://web) || die "HTTP failed; check lab 08 and any existing policies."
      [[ "$expected" == 200 ]] || die "Expected healthy web HTTP 200; got $expected."
      match "$expected" "Correct status; live Service request works." "Read the HTTP response status."
      ;;
    10)
      k get networkpolicy web-only >/dev/null 2>&1 || { todo "Create NetworkPolicy web-only."; return 1; }
      k exec allowed -- curl -fsS --max-time 5 http://web >/dev/null || { todo "Allowed client cannot reach web."; return 1; }
      rc=0
      output=$(k exec denied -- curl -fsS --max-time 5 http://web 2>&1) || rc=$?
      if [[ "$rc" == 28 || "$output" == *"exit code 28"* ]]; then pass "Allowed succeeds, denied times out."; else todo "Denied client was not blocked with a timeout."; fi
      ;;
    *) die "Choose a mini-lab number 01–10.";;
  esac
}
case "${1:-}" in
  start) require_yes "${2:-}"; start;;
  reset) require_yes "${2:-}"; context; kubectl delete ns "$ns" --ignore-not-found --wait=true --timeout=120s; start;;
  cleanup) require_yes "${2:-}"; context; kubectl delete ns "$ns" --ignore-not-found --wait=true --timeout=120s;;
  check) check "${2:-}" "${3:-}";;
  list) cat README.md;;
  0[1-9]|10) cat "labs/$1.md";;
  *) echo "Usage: ./cilium-labs/lab.sh start --yes | 01..10 | check NN [answer] | reset --yes | cleanup --yes | list"; exit 2;;
esac
