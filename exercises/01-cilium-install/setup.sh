#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
[[ $(kubectl config current-context) == kind-ckne-bare ]] || { echo "Run lab.sh env bare --yes first"; exit 2; }; ensure_ns; k create deployment web --image=nginx:1.27
