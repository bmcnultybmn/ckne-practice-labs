#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
ensure_ns; web; client allowed; rm -f status.txt
