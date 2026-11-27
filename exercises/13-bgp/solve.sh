#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
test -n "${PEER_IP:-}" || { echo 'Export PEER_IP with the external router IPv4 address'; exit 2; }
sed "s/PEER_IP/$PEER_IP/g" bgp.yaml | kubectl apply -f -
k label svc web advertise=ckne --overwrite
