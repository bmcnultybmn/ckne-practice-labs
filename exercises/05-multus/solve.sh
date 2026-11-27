#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k apply -f solution.yaml; k wait --for=condition=Ready pod/dual --timeout=180s
