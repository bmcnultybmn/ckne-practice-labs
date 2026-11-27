#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
mode=$(kubectl -n kube-system get cm cilium-config -o jsonpath='{.data.ipam}')
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
cidr=$(kubectl get node "$worker" -o jsonpath='{.spec.podCIDR}')
ip=$(k get pod -l app=web -o jsonpath='{.items[0].status.podIP}')
printf 'IPAM_MODE=%s\nPOD_CIDR=%s\nPOD_IP=%s\n' "$mode" "$cidr" "$ip" > answer.env
