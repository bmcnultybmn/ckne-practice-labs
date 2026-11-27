#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
sed "s/LAB_NAMESPACE/$ns/g" auth.yaml | k apply -f -
