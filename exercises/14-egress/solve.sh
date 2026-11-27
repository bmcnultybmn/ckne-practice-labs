#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
node=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
kubectl label node "$node" ckne-egress=true --overwrite
sed "s/TARGET_IP/$(cat target.txt)/g; s/LAB_NAMESPACE/$ns/g" policy.yaml | kubectl apply -f -
