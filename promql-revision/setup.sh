#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
kubectl get nodes
kubectl create ns promql-lab --dry-run=client -o yaml | kubectl apply -f -
cat > /tmp/promql-lab-exporter.py <<'PY'
from http.server import BaseHTTPRequestHandler, HTTPServer
import time,os
node=os.environ['NODE']
b=node=='node-b'
class Handler(BaseHTTPRequestHandler):
 def do_GET(self):
  t=int(time.monotonic())
  lines=[]
  def add(k,v,labels=''):
   lines.append(f'{k}{labels} {v}')
  total=16*1024**3 if b else 8*1024**3
  add('node_memory_MemTotal_bytes',total)
  add('node_memory_MemAvailable_bytes',total*(0.25 if b else 0.65))
  for cpu in range(2):
   for mode,rate in [('idle',0.45 if b else 0.85),('user',0.55 if b else 0.15)]:
    add('node_cpu_seconds_total',t*rate,'{cpu="%d",mode="%s"}'%(cpu,mode))
  for dev,f in [('eth0',3 if b else 1),('eth1',2),('lo',1)]:
   for name,r in [('receive_bytes',10000),('transmit_bytes',5000),('receive_packets',100),('receive_errs',2)]:
    add('node_network_'+name+'_total',t*r*f,'{device="%s"}'%dev)
  self.send_response(200);self.send_header('Content-Type','text/plain; version=0.0.4');self.end_headers();self.wfile.write(('\n'.join(lines)+'\n').encode())
HTTPServer(('0.0.0.0',9100),Handler).serve_forever()
PY
kubectl -n promql-lab create cm exporter --from-file=exporter.py=/tmp/promql-lab-exporter.py --dry-run=client -o yaml | kubectl apply -f -
for node in node-a node-b; do
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $node
  namespace: promql-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: $node
  template:
    metadata:
      labels:
        app: $node
    spec:
      containers:
      - name: exporter
        image: python:3.12-alpine
        command: ["python","/code/exporter.py"]
        env:
        - name: NODE
          value: $node
        volumeMounts:
        - name: code
          mountPath: /code
      volumes:
      - name: code
        configMap:
          name: exporter
---
apiVersion: v1
kind: Service
metadata:
  name: $node
  namespace: promql-lab
spec:
  selector:
    app: $node
  ports:
  - port: 9100
EOF
done
cat > /tmp/promql-lab-prometheus.yml <<'EOF'
global:
  scrape_interval: 5s
scrape_configs:
- job_name: node-exporter
  static_configs:
  - targets: ['node-a:9100']
    labels:
      instance: node-a
  - targets: ['node-b:9100']
    labels:
      instance: node-b
EOF
kubectl -n promql-lab create cm prometheus --from-file=prometheus.yml=/tmp/promql-lab-prometheus.yml --dry-run=client -o yaml | kubectl apply -f -
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: prometheus
  namespace: promql-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: prometheus
  template:
    metadata:
      labels:
        app: prometheus
    spec:
      containers:
      - name: prometheus
        image: prom/prometheus:v3.5.0
        args: ["--config.file=/etc/prometheus/prometheus.yml","--storage.tsdb.path=/prometheus"]
        ports:
        - containerPort: 9090
        volumeMounts:
        - name: config
          mountPath: /etc/prometheus
      volumes:
      - name: config
        configMap:
          name: prometheus
EOF
for app in node-a node-b prometheus; do kubectl -n promql-lab rollout status deploy/$app --timeout=180s; done
echo 'Start port forwarding in a separate terminal as described on the question page.'
