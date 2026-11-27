#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k expose deployment web --port=8080 --target-port=80; k expose deployment web --name=web-node --type=NodePort --port=80 --target-port=80; k patch svc web-node --type=json -p '[{"op":"replace","path":"/spec/ports/0/nodePort","value":30081}]'
