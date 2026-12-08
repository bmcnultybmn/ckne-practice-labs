#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")"
score=0
mark(){ local n=$1 label=$2; shift 2; if "$@"; then echo "PASS +$n: $label"; score=$((score+n)); else echo "FAIL  0/$n: $label"; fi; }
cm(){ kubectl -n kube-system get cm cilium-config -o "go-template={{index .data \"$1\"}}" 2>/dev/null; }
annotation(){ kubectl -n finance get svc "$1" -o 'go-template={{index .metadata.annotations "service.cilium.io/lb-algorithm"}}' 2>/dev/null; }
config_ok(){ [[ $(cm bpf-lb-algorithm-annotation) == true ]]; }
global_ok(){ local v; v=$(cm bpf-lb-algorithm) || return 1; [[ $v == random || -z $v || $v == '<no value>' ]]; }
recreated(){ local u; u=$(kubectl -n finance get svc payments-svc -o jsonpath='{.metadata.uid}' 2>/dev/null); [[ -s .original-uid && -n $u && $u != "$(cat .original-uid)" ]]; }
annotated(){ [[ $(annotation payments-svc) == maglev ]]; }
control(){ local u a; u=$(kubectl -n finance get svc catalog-svc -o jsonpath='{.metadata.uid}' 2>/dev/null); a=$(annotation catalog-svc); [[ -s .catalog-uid && $u == "$(cat .catalog-uid)" && $a != maglev ]]; }
healthy(){ kubectl -n kube-system rollout status ds/cilium --timeout=15s >/dev/null 2>&1; }
mark 2 'Per-service feature enabled in Cilium configuration' config_ok
mark 1 'Global algorithm remains random' global_ok
mark 2 'Target service has requested algorithm' annotated
mark 1 'Target service recreated' recreated
mark 1 'Control service unchanged' control
mark 1 'Both services reachable' bash -c 'kubectl -n finance exec client -- wget -q -T 5 -O /dev/null http://payments-svc && kubectl -n finance exec client -- wget -q -T 5 -O /dev/null http://catalog-svc'
mark 1 'Cilium DaemonSet healthy' healthy
echo "Automated score: $score/9. Remaining 1 mark: manually verify native Maglev table evidence for payments-svc NodePort; save output in evidence.txt."
