#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
k exec debug -- ip route > routes.txt
k exec debug -- sh -c 'timeout 10 tcpdump -l -nn -i any -c 6 tcp port 80 > /tmp/trace 2>&1 & p=$!; sleep 1; curl -fsS http://web >/dev/null; wait $p || true; cat /tmp/trace' > capture.txt
