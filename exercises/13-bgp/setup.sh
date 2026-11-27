#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
need_crd ciliumbgpclusterconfigs.cilium.io; ensure_ns; web; k expose deployment web --type=LoadBalancer --port=80; echo "Set up the external FRR router following the instructions in README.md before configuring peers."
