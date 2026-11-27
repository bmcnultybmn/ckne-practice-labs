#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
[[ $(kubectl config current-context) == kind-ckne-cilium ]] || { echo 'Dedicated Kind Cilium only'; exit 2; }; helm -n kube-system get values cilium -o yaml > original-values.yaml; base
