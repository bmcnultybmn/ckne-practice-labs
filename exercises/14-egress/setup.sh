#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
need_crd ciliumegressgatewaypolicies.cilium.io; require docker; ensure_ns; client allowed
[[ $(kubectl config current-context) == kind-ckne-cilium ]] || { echo 'Use the dedicated Kind Cilium context'; exit 2; }
docker run -d --name ckne14-target --network kind nginx:1.27
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' ckne14-target > target.txt
