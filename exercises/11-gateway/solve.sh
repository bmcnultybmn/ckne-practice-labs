#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k apply -f solution.yaml
