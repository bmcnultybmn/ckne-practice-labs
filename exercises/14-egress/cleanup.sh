#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
kubectl delete ciliumegressgatewaypolicy ckne-egress --ignore-not-found; kubectl label node -l ckne-egress=true ckne-egress- || true; docker rm -f ckne14-target || true; kubectl delete ns "$ns" --ignore-not-found; rm -f target.txt
