#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k patch networkpolicy web-ingress --type=merge -p '{"spec":{"ingress":[{"from":[{"podSelector":{"matchLabels":{"role":"allowed"}}}]}]}}'
