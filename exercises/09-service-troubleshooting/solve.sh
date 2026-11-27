#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"web"},"ports":[{"port":80,"targetPort":80,"protocol":"TCP"}]}}'
