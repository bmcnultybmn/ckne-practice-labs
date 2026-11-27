#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
need_crd gateways.gateway.networking.k8s.io; require openssl; base
