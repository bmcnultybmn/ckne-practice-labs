#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")"
ns=helm-lab
rel(){ helm status "$1" -n "${2:-$ns}" >/dev/null 2>&1; }
val(){ kubectl -n "$ns" get cm "$1-settings" -o "jsonpath={.data.$2}" 2>/dev/null; }
rep(){ kubectl -n "$ns" get deploy "$1" -o 'jsonpath={.spec.replicas}' 2>/dev/null; }
port(){ kubectl -n "$ns" get svc "$1" -o 'jsonpath={.spec.ports[0].port}' 2>/dev/null; }
state(){ rel "$1" && [[ $(rep "$1") == "$2" && $(val "$1" message) == "$3" && $(port "$1") == "$4" && $(val "$1" feature) == "$5" ]]; }
has(){ grep -Eq "$2" "$1" 2>/dev/null; }
case "${1:-}" in
1|01) has 01.txt 'existing[[:space:]]+helm-lab' && has 01.txt 'hidden[[:space:]]+helm-other';;
2|02) has 02.txt 'NAME: existing' && has 02.txt 'NAMESPACE: helm-lab' && has 02.txt 'STATUS: deployed' && has 02.txt 'REVISION:';;
3|03) has 03.yaml 'replicaCount: 2' && has 03.yaml 'preserve-me' && has 03.yaml 'port: 8080' && ! has 03.yaml '^image:';;
4|04) has 04.yaml '^image:' && has 04.yaml '^feature:' && has 04.yaml 'preserve-me';;
5|05) has 05.yaml 'kind: Deployment' && has 05.yaml 'kind: Service' && has 05.yaml 'kind: ConfigMap';;
6|06) has 06.txt 'cilium[[:space:]]+https://helm.cilium.io';;
7|07) [[ $(grep -c '^cilium/cilium[[:space:]]' 07.txt 2>/dev/null) -gt 1 ]];;
8|08) has 08.yaml '^kubeProxyReplacement:' && has 08.yaml '^loadBalancer:';;
9|09) state fresh 1 default 80 false;;
10) state overrides 2 hello-helm 8081 false;;
11) state existing 3 preserve-me 8080 false;;
12) state existing 3 preserve-me 8080 true;;
13) has 13.yaml 'replicaCount: 4' && has 13.yaml 'message: file-upgrade' && state existing 4 file-upgrade 8080 true;;
14) has 14.txt 'replicas: 5' && state existing 4 file-upgrade 8080 true;;
15) python3 -c 'import json; x=json.load(open("15.json")); assert len(x)>=4 and all("revision" in r for r in x)';;
16) state existing 3 preserve-me 8080 true;;
17) state existing 1 default 80 false;;
18) helm lint ./chart >/dev/null && has 18.yaml 'replicas: 2' && has 18.yaml 'port: 8082' && has 18.yaml 'name: preview' && ! rel preview;;
19) helm show chart training-web-0.1.0.tgz >/dev/null;;
20) state final 2 final-ready 80 false && ! rel fresh && ! rel overrides && rel existing && rel hidden helm-other && kubectl -n "$ns" rollout status deploy/final --timeout=15s >/dev/null;;
*) echo 'Usage: bash check.sh 01 ... 20'; exit 2;;
esac
result=$?
if [[ $result == 0 ]]; then echo "PASS: exercise $1 (state/evidence check)"; else echo "FAIL: exercise $1 — review the stated requirements"; fi
exit "$result"
