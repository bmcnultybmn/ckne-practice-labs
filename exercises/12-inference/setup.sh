#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
need_crd inferencepools.inference.networking.k8s.io; ensure_ns; k create deployment models --image=nginx:1.27; k patch deploy models --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","command":["sh","-c","sed -i s/80/8000/g /etc/nginx/conf.d/default.conf; exec nginx -g \"daemon off;\""]}]}}}}'; ready models
