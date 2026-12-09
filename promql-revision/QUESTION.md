# PromQL prerequisites — 20 practical exercises

## Step 0 — Playground

Open the [standard Killercoda Kubernetes Playground](https://killercoda.com/playgrounds/scenario/kubernetes). No Helm, Cilium or specialist scenario required. Run `kubectl get nodes`, `python3 --version` and `curl --version`.

## Step 1 — Download

Run each command separately:

```bash
mkdir -p ~/promql-revision
cd ~/promql-revision
wget -O setup.sh https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/promql-revision/setup.sh
wget -O check.py https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/promql-revision/check.py
```

## Step 2 — Setup

```bash
bash setup.sh
```

This deploys real Prometheus and two simulated node exporters in namespace promql-lab. Their deterministic metrics are deliberately simplified; no real host metrics are collected. This gives consistent exercise answers.

Open a second terminal and keep this running:

```bash
kubectl -n promql-lab port-forward deployment/prometheus 9090:9090
```

In your original terminal verify:

```bash
curl -sG http://127.0.0.1:9090/api/v1/query --data-urlencode 'query=up'
```

Both node-exporter targets should return 1. Allow at least 70 seconds of successful scraping before attempting rate exercises.

## Step 3 — Answer format and marking

For each question, save **only the PromQL expression**, not shell commands or JSON, to the named file. For example, use `nano 01.promql` or `vi 01.promql`. Run `python3 check.py 01` to mark question 1. The checker executes your query and a reference query at the same timestamp and compares label sets and numeric results (ignoring the metric name). Alternative equivalent expressions are accepted.

To execute any answer directly and inspect JSON, use:

```bash
curl -sG http://127.0.0.1:9090/api/v1/query --data-urlencode "query=$(cat 01.promql)"
```

## Metric inventory

| Metric | Labels in addition to instance and job | Type |
|---|---|---|
| up | none | gauge |
| node_cpu_seconds_total | cpu, mode | counter |
| node_memory_MemTotal_bytes | none | gauge |
| node_memory_MemAvailable_bytes | none | gauge |
| node_network_receive_bytes_total | device | counter |
| node_network_transmit_bytes_total | device | counter |
| node_network_receive_packets_total | device | counter |
| node_network_receive_errs_total | device | counter |

Instances: node-a, node-b. Job: node-exporter. CPU modes: idle, user. Devices: eth0, eth1, lo. CPU cores: 0, 1.

## Questions

### A — Selectors and discovery

**01 — Select all node exporter scrape health series.**

Save to `01.promql`. Target: 2 minutes.

**02 — Select scrape health for node-a only.**

Save to `02.promql`. Target: 2 minutes.

**03 — Select CPU counters for idle mode on both nodes.**

Save to `03.promql`. Target: 2 minutes.

**04 — Select network receive byte counters for interfaces whose name starts with eth.**

Save to `04.promql`. Target: 2 minutes.

**05 — Select network transmit byte counters excluding loopback.**

Save to `05.promql`. Target: 2 minutes.

### B — Aggregation and arithmetic

**06 — Return the number of node exporter targets.**

Save to `06.promql`. Target: 3 minutes.

**07 — Return total physical memory in bytes across both nodes.**

Save to `07.promql`. Target: 3 minutes.

**08 — Return used memory in bytes per instance, defined as total minus available.**

Save to `08.promql`. Target: 3 minutes.

**09 — Return used memory percentage per instance, using total minus available divided by total.**

Save to `09.promql`. Target: 3 minutes.

**10 — Return only nodes with memory usage strictly above 60 percent; retain percentage values.**

Save to `10.promql`. Target: 3 minutes.

### C — Counters and networking

**11 — Return per-second receive byte rate per instance and device, using a one-minute window.**

Save to `11.promql`. Target: 4 minutes.

**12 — Return per-second transmit byte rate for eth0, grouped by instance, using a one-minute window.**

Save to `12.promql`. Target: 4 minutes.

**13 — Return total non-loopback receive throughput per node in bits per second, using a one-minute rate window.**

Save to `13.promql`. Target: 4 minutes.

**14 — Return estimated increase in eth0 receive bytes per node over one minute.**

Save to `14.promql`. Target: 4 minutes.

### D — Exam-style combined queries

**15 — Return CPU utilisation percent per instance, defined as 100 times one minus mean idle CPU rate across cores, with a one-minute window.**

Save to `15.promql`. Target: 4 minutes.

**16 — Return the highest-memory-utilisation node only, with its utilisation percentage.**

Save to `16.promql`. Target: 4 minutes.

**17 — Return average available memory per instance over the last minute.**

Save to `17.promql`. Target: 4 minutes.

**18 — Return count of CPU counter series grouped by instance and mode.**

Save to `18.promql`. Target: 4 minutes.

**19 — Return the ratio of eth0 receive errors to received packets per instance over one minute, expressed as a percentage.**

Save to `19.promql`. Target: 4 minutes.

**20 — Return nodes whose CPU utilisation exceeds 30 percent AND memory utilisation exceeds 60 percent. Return CPU utilisation values, matched on instance. Use a one-minute CPU rate window.**

Save to `20.promql`. Target: 4 minutes.

## References

[PromQL basics](https://prometheus.io/docs/prometheus/latest/querying/basics/) · [Query examples](https://prometheus.io/docs/prometheus/latest/querying/examples/) · [HTTP API](https://prometheus.io/docs/prometheus/latest/querying/api/)

## Reset

Answers are independent. To retry, simply edit the answer file and rerun its checker. If the playground expires, start a new one and repeat steps 0–2. To remove the lab resources, delete namespace promql-lab (only in the disposable playground).
