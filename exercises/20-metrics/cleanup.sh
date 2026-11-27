#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
kubectl delete ns "$ns" --ignore-not-found; rm -f metrics.txt answer.env pf.log
