#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
need_crd network-attachment-definitions.k8s.cni.cncf.io; ensure_ns
