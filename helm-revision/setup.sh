#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
command -v helm >/dev/null
command -v kubectl >/dev/null
kubectl get nodes
mkdir -p chart/templates
cat > chart/Chart.yaml <<'EOF'
apiVersion: v2
name: training-web
version: 0.1.0
appVersion: "1.27"
EOF
cat > chart/values.yaml <<'EOF'
replicaCount: 1
image:
  repository: nginx
  tag: "1.27-alpine"
service:
  type: ClusterIP
  port: 80
feature:
  enabled: false
message: default
EOF
cat > chart/templates/deployment.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}
    spec:
      containers:
      - name: nginx
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports:
        - containerPort: 80
EOF
cat > chart/templates/service.yaml <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}
spec:
  type: {{ .Values.service.type }}
  selector:
    app: {{ .Release.Name }}
  ports:
  - port: {{ .Values.service.port }}
    targetPort: 80
EOF
cat > chart/templates/configmap.yaml <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-settings
data:
  message: {{ .Values.message | quote }}
  feature: {{ .Values.feature.enabled | quote }}
EOF
cat > custom.yaml <<'EOF'
replicaCount: 2
message: preserve-me
service:
  port: 8080
EOF
for ns in helm-lab helm-other; do kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -; done
helm upgrade --install existing ./chart -n helm-lab --reset-values -f custom.yaml --wait --timeout 180s
helm upgrade --install hidden ./chart -n helm-other --reset-values --wait --timeout 180s
echo 'Ready. Work from this directory. Open the GitHub question page.'
