#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k patch deployment web --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","readinessProbe":{"httpGet":{"path":"/","port":80}}}]}}}}'; ready web
