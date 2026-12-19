#!/usr/bin/env bash
set -euo pipefail
NS=net-revision-18
kubectl -n "$NS" exec probe -- sh -c 'test -s /tmp/ckne18-conntrack.txt && grep -q "tcp" /tmp/ckne18-conntrack.txt && grep -Eq "dport=80|sport=80" /tmp/ckne18-conntrack.txt'
echo 'PASS: conntrack evidence saved. Manually verify original 5-tuple and state.'
