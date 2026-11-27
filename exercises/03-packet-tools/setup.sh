#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
base; k run debug --image=nicolaka/netshoot:v0.13 --restart=Never --command -- sleep 36000; k wait --for=condition=Ready pod/debug --timeout=180s; rm -f capture.txt routes.txt
