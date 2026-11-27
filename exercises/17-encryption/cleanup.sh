#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
if [[ -s original-values.yaml ]]; then helm upgrade cilium cilium/cilium -n kube-system --version 1.20.0 --reset-values -f original-values.yaml --wait --timeout 8m; fi; kubectl delete ns "$ns" --ignore-not-found; rm -f original-values.yaml
