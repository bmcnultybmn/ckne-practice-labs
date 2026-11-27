#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
base; k patch deployment web --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","readinessProbe":{"httpGet":{"path":"/not-found","port":80}}}]}}}}'

k rollout status deployment/web --timeout=30s || true
