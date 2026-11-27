#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k expose deployment web --port=80; kubectl -n kube-system exec ds/cilium -- cilium-dbg status > status.txt
