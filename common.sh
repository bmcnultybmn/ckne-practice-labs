#!/usr/bin/env bash
# Source from lab scripts. Only use on disposable clusters.
set -o pipefail
ns=${LAB_NS:?run through lab.sh}
k(){ kubectl -n "$ns" "$@"; }
require(){ command -v "$1" >/dev/null || { echo "Missing $1" >&2; return 42; }; }
ready(){ k rollout status deployment/"$1" --timeout=180s; }
ensure_ns(){ kubectl create ns "$ns" --dry-run=client -o yaml | kubectl apply -f -; }
web(){ k create deployment "${1:-web}" --image=nginx:1.27 --replicas=1; ready "${1:-web}"; }
client(){ k run "$1" --image=curlimages/curl:8.12.1 --labels="role=$1" --restart=Never --command -- sleep 36000; k wait --for=condition=Ready pod/"$1" --timeout=180s; }
http(){ k exec "$1" -- curl -fsS --connect-timeout 3 --max-time 6 "$2"; }
blocked_http(){ local out rc=0; out=$(k exec "$1" -- curl -fsS --connect-timeout 3 --max-time 6 "$2" 2>&1) || rc=$?; [[ $rc -eq 28 || $out == *'exit code 28'* ]] || { echo "$out"; return 1; }; }
json(){ k get "$1" "$2" -o "jsonpath=$3"; }
eq(){ [[ "$1" == "$2" ]] || { echo "actual=$1 expected=$2"; return 1; }; }
exists(){ k get "$@" >/dev/null; }
base(){ ensure_ns; web; k expose deployment web --port=80 --target-port=80; client allowed; }
cilium_ready(){ kubectl -n kube-system rollout status ds/cilium --timeout=15s; }
need_crd(){ kubectl get crd "$1" >/dev/null || { echo "Required CRD $1 missing; see environment setup"; return 42; }; }
need_context(){ kubectl config get-contexts -o name | grep -Fxq "$1" || { echo "Missing context $1"; return 42; }; }
