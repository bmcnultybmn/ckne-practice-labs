#!/usr/bin/env bash
# Inspect the existing debug pod without changing its capture or generating traffic.
set -euo pipefail
if (( $# > 1 )); then echo "Usage: $0 [capture-path-inside-pod]" >&2; exit 2; fi
kubectl -n ckne-03 exec -i debug -- sh -s -- "${1:-}" <<'POD_CHECK'
trace=$1
if [ -z "$trace" ]; then
    for candidate in /tmp/trace.txt /tmp/trace /tmp/capture.txt capture.txt; do
        if [ -s "$candidate" ]; then trace=$candidate; break; fi
    done
    trace=${trace:-/tmp/trace.txt}
fi
passed=0
check() {
    label=$1
    shift
    if "$@"; then
        printf '[PASS] %s\n' "$label"
        passed=$((passed + 1))
    else
        printf '[TODO] %s\n' "$label"
    fi
}
has_route() { ip route | grep -Eq 'default|dev eth'; }
has_tcp() { test -r "$trace" && grep -Eq 'Flags \[' "$trace"; }
has_port80() { test -r "$trace" && grep -Eq '\.80[ >:]' "$trace"; }
printf 'Lab 03: debug pod | capture: %s\n\n' "$trace"
check 'Live routing table has a default or Ethernet route' has_route
check 'Saved capture contains TCP flags' has_tcp
check 'Saved capture shows port 80' has_port80
if [ ! -r "$trace" ]; then
    printf '\nCapture not readable. Supply its exact path in the pod.\n'
fi
printf '\nCompleted: %s/3 | Remaining: %s\n' "$passed" "$((3 - passed))"
printf 'Note: this checks the live route table, not whether routes.txt was saved.\n'
[ "$passed" -eq 3 ]
POD_CHECK
