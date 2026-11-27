#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
base; client denied; k apply -f policy.yaml; rm -f flows.txt
