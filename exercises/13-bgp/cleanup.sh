#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
kubectl delete ciliumbgpclusterconfig ckne-bgp --ignore-not-found; kubectl delete ciliumbgppeerconfig ckne-peer --ignore-not-found; kubectl delete ciliumbgpadvertisement ckne-ad --ignore-not-found; kubectl delete ciliumloadbalancerippool ckne-pool --ignore-not-found; kubectl delete ns "$ns" --ignore-not-found
