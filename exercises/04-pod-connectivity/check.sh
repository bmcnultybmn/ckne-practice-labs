#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec ../../lab.sh check 04 "$@"
