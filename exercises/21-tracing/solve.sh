#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
echo 'Open the Jaeger UI or query /api/traces after generating requests. Export one full trace JSON to trace.json.'
echo 'Set SLOW_SERVICE to the service with the longest relevant span in answer.env.'
