#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
require cilium; need_context kind-ckne-mesh1; need_context kind-ckne-mesh2
for c in kind-ckne-mesh1 kind-ckne-mesh2; do kubectl --context "$c" create ns "$ns" --dry-run=client -o yaml | kubectl --context "$c" apply -f -; done
kubectl --context kind-ckne-mesh2 -n "$ns" create deployment web --image=nginx:1.27
kubectl --context kind-ckne-mesh2 -n "$ns" rollout status deployment/web --timeout=180s
kubectl --context kind-ckne-mesh2 -n "$ns" expose deploy web --port=80
kubectl --context kind-ckne-mesh1 -n "$ns" create service clusterip web --tcp=80:80
kubectl config use-context kind-ckne-mesh1; client allowed
