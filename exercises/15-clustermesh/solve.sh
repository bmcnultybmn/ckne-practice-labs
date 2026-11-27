#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
for c in kind-ckne-mesh1 kind-ckne-mesh2; do cilium clustermesh enable --context "$c" --service-type NodePort; done
for c in kind-ckne-mesh1 kind-ckne-mesh2; do cilium clustermesh status --context "$c" --wait; done
cilium clustermesh connect --context kind-ckne-mesh1 --destination-context kind-ckne-mesh2
for c in kind-ckne-mesh1 kind-ckne-mesh2; do kubectl --context "$c" -n "$ns" annotate svc web service.cilium.io/global=true --overwrite; done
