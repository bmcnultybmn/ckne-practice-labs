#!/usr/bin/env bash
set -euo pipefail
kubectl create namespace net-revision-17 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n net-revision-17 apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: proxy-app
spec:
  replicas: 1
  selector:
    matchLabels: {app: proxy-app}
  template:
    metadata:
      labels: {app: proxy-app}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: proxy-svc
spec:
  selector: {app: proxy-app}
  ports:
  - name: http
    port: 1234
    targetPort: 8080
YAML
kubectl -n net-revision-17 rollout status deploy/proxy-app --timeout=120s
echo 'Setup complete. Now read QUESTION.md.'
