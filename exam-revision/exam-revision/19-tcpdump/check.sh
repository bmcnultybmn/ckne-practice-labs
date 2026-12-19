#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test -f answer.txt
test "$(tr -d '[:space:]' < answer.txt)" = receiver-2
echo 'PASS: receiver identified.'
