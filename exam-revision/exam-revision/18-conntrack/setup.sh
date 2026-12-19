#!/usr/bin/env bash
set -euo pipefail
kubectl create ns net-revision-18 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n net-revision-18 apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
spec:
  replicas: 1
  selector:
    matchLabels: {app: backend}
  template:
    metadata:
      labels: {app: backend}
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: backend
spec:
  selector: {app: backend}
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: v1
kind: Pod
metadata:
  name: probe
spec:
  containers:
  - name: tools
    image: nicolaka/netshoot:v0.13
    securityContext:
      capabilities:
        add: ["NET_ADMIN", "NET_RAW"]
    command: ["/bin/sh", "-c", "sleep infinity"]
YAML
kubectl -n net-revision-18 wait --for=condition=Ready pod/probe --timeout=150s
kubectl -n net-revision-18 rollout status deploy/backend --timeout=150s
echo 'Ready. Read QUESTION.md'
