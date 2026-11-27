#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
base; k patch svc web --type=merge -p '{"spec":{"selector":{"app":"wrong"},"ports":[{"port":80,"targetPort":81,"protocol":"TCP"}]}}'
