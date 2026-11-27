#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
base; kubectl -n kube-system get cm coredns -o json > original-coredns.json
