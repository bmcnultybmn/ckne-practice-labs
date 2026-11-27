# Lab 20: Inspect Cilium Prometheus metrics

Environment: `cilium` | Tutorial, not timed.

Read the Cilium agent Prometheus endpoint. Save raw metrics in metrics.txt and identify a drop counter (or another network counter present in this version) in answer.env. Generate traffic and compare counter values before and after.

## Completion checklist
- Metrics output contains Prometheus metadata
- Metric name recorded
- Recorded metric exists in scrape

Run `./lab.sh check 20` from the repository root.
This is a raw metrics investigation, not a full Prometheus deployment or PromQL alerting exercise. Counter deltas and interpretation are manual follow-ups.
