#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
helm upgrade cilium cilium/cilium -n kube-system --version 1.20.0 --reuse-values --set encryption.enabled=true --set encryption.type=wireguard --wait --timeout 8m
kubectl -n kube-system rollout restart ds/cilium
kubectl -n kube-system rollout status ds/cilium --timeout=300s
