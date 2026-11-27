#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
ensure_ns; echo 'Install a tracing-enabled Istio sample such as Bookinfo and Jaeger per README; generate traffic before checking.'; rm -f trace.json answer.env
