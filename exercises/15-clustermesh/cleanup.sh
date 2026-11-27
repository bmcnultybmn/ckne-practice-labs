#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
for c in kind-ckne-mesh1 kind-ckne-mesh2; do kubectl --context "$c" delete ns "$ns" --ignore-not-found; done
