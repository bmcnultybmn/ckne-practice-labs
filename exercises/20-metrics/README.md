# Lab 20: Inspect Cilium Prometheus metrics

Environment: `cilium` | Tutorial, not timed.

Read the Cilium agent Prometheus endpoint. Save raw metrics in metrics.txt and identify a drop counter (or another network counter present in this version) in answer.env. Generate traffic and compare counter values before and after.

## Completion checklist
- Metrics output contains Prometheus metadata
- Metric name recorded
- Recorded metric exists in scrape

Run `./lab.sh check 20` from the repository root.
This is a raw metrics investigation, not a full Prometheus deployment or PromQL alerting exercise. Counter deltas and interpretation are manual follow-ups.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

The baseline enables Cilium Prometheus metrics. The exercise collects raw agent metrics; a separate Prometheus server is not required for its scored checks.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 20 --yes
./lab.sh question 20
./lab.sh check 20
./lab.sh shell 20
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl -n kube-system get pods -l k8s-app=cilium
kubectl -n kube-system get svc
kubectl -n kube-system get cm cilium-config -o yaml | grep -i prometheus
# In a separate terminal, inspect agent port forwarding:
# kubectl -n kube-system port-forward ds/cilium 9962:9962
# From the lab shell, once forwarding is running:
# curl -fsS http://127.0.0.1:9962/metrics | head
```

Confirm the actual metrics port from your installed configuration. Save the full scrape in metrics.txt; record an existing network metric in answer.env using the key required by the lab checker (see lab.json). Generate traffic and compare two scrapes. Stop the port-forward process when finished.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 20 --verbose
./lab.sh hint 20
# Only if stuck, reveal the reference answer:
./lab.sh solution 20
# After completion, on the same disposable context:
./lab.sh cleanup 20 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 20 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
