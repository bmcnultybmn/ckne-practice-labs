# E18 — Metrics investigation

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E18 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Scrape Cilium metrics into coursework/cilium/.work/metrics.txt. Identify a real counter and enter its metric name. No Prometheus install needed.

## Check

```bash
./coursework/cilium/lab.sh check E18
```

- Raw Cilium metrics
- Counter exists

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E18`, then `./coursework/cilium/lab.sh solution E18`. 
