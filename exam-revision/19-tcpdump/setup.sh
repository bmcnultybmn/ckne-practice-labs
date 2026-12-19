#!/usr/bin/env bash
set -euo pipefail
NS=net-revision-19
kubectl create ns "$NS" --dry-run=client -o yaml | kubectl apply -f -
for i in 1 2 3; do
cat <<YAML | kubectl -n "$NS" apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: receiver-$i
spec:
  replicas: 1
  selector:
    matchLabels: {app: receiver-$i}
  template:
    metadata:
      labels: {app: receiver-$i}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
---
apiVersion: v1
kind: Service
metadata:
  name: receiver-$i
spec:
  selector: {app: receiver-$i}
  ports:
  - port: 80
    targetPort: 80
YAML
done
for i in 1 2 3; do kubectl -n "$NS" rollout status deploy/receiver-"$i" --timeout=150s; done
target=receiver-2
kubectl -n "$NS" apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: sender
spec:
  containers:
  - name: send
    image: nicolaka/netshoot:v0.13
    securityContext:
      capabilities:
        add: ["NET_RAW"]
    command: ["/bin/sh","-c"]
    args:
    - 'while true; do curl -sS -m 2 http://$target/ >/dev/null || true; sleep 1; done'
YAML
kubectl -n "$NS" wait --for=condition=Ready pod/sender --timeout=150s
echo 'Ready. Inspect packets; answer.txt must hold receiver name.'
