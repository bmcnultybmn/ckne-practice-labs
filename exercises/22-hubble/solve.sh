#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
http allowed http://web >/dev/null
blocked_http denied http://web || true
for pod in $(kubectl -n kube-system get pod -l k8s-app=cilium -o name); do kubectl -n kube-system exec "$pod" -- hubble observe --namespace "$ns" --last 100 || true; done > flows.txt
