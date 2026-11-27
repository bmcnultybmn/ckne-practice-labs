# Reference solution

From the lab directory, with the lab environment selected:

```bash
pod=$(kubectl -n kube-system get pod -l k8s-app=cilium -o jsonpath='{.items[0].metadata.name}')
kubectl -n kube-system port-forward pod/"$pod" 19962:9962 > pf.log 2>&1 & pf=$!; trap 'kill "$pf" 2>/dev/null || true' EXIT
for i in {1..15}; do if curl -fsS http://127.0.0.1:19962/metrics > metrics.txt; then break; fi; sleep 1; done
metric=$(grep '^cilium_.*\(_total\|_count\)' metrics.txt | head -1 | cut -d'{' -f1 | cut -d' ' -f1 || true)
printf 'METRIC=%s\n' "$metric" > answer.env
```

Run the checker again after resources converge.
This is a raw metrics investigation, not a full Prometheus deployment or PromQL alerting exercise. Counter deltas and interpretation are manual follow-ups.
