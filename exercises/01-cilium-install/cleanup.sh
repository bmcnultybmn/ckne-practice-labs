#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
kubectl delete ns "$ns" --ignore-not-found; helm --kube-context kind-ckne-bare uninstall cilium -n kube-system --ignore-not-found
