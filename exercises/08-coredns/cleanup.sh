#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
if [[ -f original-coredns.json ]]; then python3 -c 'import json; print(json.dumps({"data":json.load(open("original-coredns.json"))["data"]}))' > restore.json; kubectl -n kube-system patch cm coredns --type=merge --patch-file restore.json; kubectl -n kube-system rollout restart deploy/coredns; fi; kubectl delete ns "$ns" --ignore-not-found; rm -f original-coredns.json patch.json restore.json
