# Node Exporter and PromQL

## Playground and prerequisites
Any Kubernetes playground with Helm and internet access; hostPath/hostNetwork privileges permitted. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-metrics
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm show values prometheus-community/prometheus > /tmp/gap-prom-values.yaml
kubectl get nodes
```

## Exam task (20–30 minutes)
Install Prometheus chart release gap-prom in gap-metrics with alertmanager and pushgateway disabled; enable node exporter DaemonSet. Verify all desired exporter pods ready and Prometheus target UP. Port-forward Prometheus service to 9090. Query node_network_receive_bytes_total via HTTP API; save JSON to ~/gap-metrics.json. Also query rate(node_network_receive_bytes_total[5m]) after sufficient samples. Do not use fabricated metrics.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n gap-metrics get ds,pods,svc
kubectl -n gap-metrics port-forward svc/gap-prom-server 9090:80
# In second terminal:
curl -sSG http://localhost:9090/api/v1/query --data-urlencode 'query=node_network_receive_bytes_total' > ~/gap-metrics.json
python3 -m json.tool ~/gap-metrics.json
```

## Reset
```bash
helm uninstall gap-prom -n gap-metrics
kubectl delete ns gap-metrics
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
