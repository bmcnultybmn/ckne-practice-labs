#!/usr/bin/env bash
set -euo pipefail
NS=net-revision-17
kubectl -n "$NS" get deployment proxy-app >/dev/null
kubectl -n "$NS" get service proxy-svc -o jsonpath='{.spec.ports[0].targetPort}' | grep -qx '8080'
kubectl -n "$NS" get deploy proxy-app -o json | python3 -c 'import json,sys; p=json.load(sys.stdin)["spec"]["template"]["spec"]; x=[i for i in p.get("initContainers",[]) if i["name"]=="redirect"]; assert len(x)==1; x=x[0]; assert x.get("restartPolicy")=="Always"; assert "NET_ADMIN" in x.get("securityContext",{}).get("capabilities",{}).get("add",[])'
kubectl -n "$NS" rollout status deploy/proxy-app --timeout=150s
kubectl -n "$NS" run nft-check-$$ --rm -i --restart=Never --image=curlimages/curl:8.11.1 --command -- sh -c 'curl -fSs --retry 8 --retry-delay 2 --max-time 5 http://proxy-svc:1234/ | grep -qi nginx'
echo 'PASS: nftables rules provide Service connectivity.'
