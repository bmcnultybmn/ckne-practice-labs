# E07 — Repair an L7 rule

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E07 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Existing web-access allows POST /index.html. Repair it to allow GET / and block GET /index.html.

## Check

```bash
./coursework/cilium/lab.sh check E07
```

- Root allowed
- Other path forbidden

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E07`, then `./coursework/cilium/lab.sh solution E07`. 
