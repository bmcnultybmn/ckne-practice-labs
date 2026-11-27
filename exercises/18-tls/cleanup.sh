#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
kubectl delete ns "$ns" --ignore-not-found; rm -f tls.key tls.crt
