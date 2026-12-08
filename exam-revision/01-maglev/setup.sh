#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for cmd in kubectl helm; do command -v "$cmd" >/dev/null || { echo "Missing $cmd"; exit 1; }; done
kubectl -n kube-system get ds cilium >/dev/null
helm status cilium -n kube-system >/dev/null
kubectl -n kube-system rollout status ds/cilium --timeout=180s
kubectl create ns finance --dry-run=client -o yaml | kubectl apply -f -
kubectl -n finance create deployment payments --image=nginx:1.27-alpine --replicas=3 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n finance create deployment catalog --image=nginx:1.27-alpine --replicas=2 --dry-run=client -o yaml | kubectl apply -f -
for app in payments catalog; do
 kubectl -n finance delete svc "$app-svc" --ignore-not-found
 kubectl -n finance expose deployment "$app" --name="$app-svc" --type=NodePort --port=80 --target-port=80
 kubectl -n finance rollout status deployment/"$app" --timeout=180s
done
kubectl -n finance delete pod client --ignore-not-found
kubectl -n finance run client --image=busybox:1.36 --restart=Never --command -- sleep 86400
kubectl -n finance wait --for=condition=Ready pod/client --timeout=120s
kubectl -n finance get svc payments-svc -o jsonpath='{.metadata.uid}' > .original-uid
kubectl -n finance get svc catalog-svc -o jsonpath='{.metadata.uid}' > .catalog-uid
printf '\nBaseline Cilium settings (must show random or unset, annotation disabled or unset, kube-proxy replacement true):\n'
kubectl -n kube-system get cm cilium-config -o go-template='{{index .data "bpf-lb-algorithm"}} {{index .data "bpf-lb-algorithm-annotation"}} {{index .data "kube-proxy-replacement"}}{{"\n"}}'
echo 'Setup complete. Read QUESTION.md; run bash check.sh after attempting.'
