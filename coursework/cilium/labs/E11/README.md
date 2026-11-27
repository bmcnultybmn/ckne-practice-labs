# E11 — Collect drop evidence

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E11 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

The existing policy is correct. Save Hubble DROPPED output from denied and FORWARDED output from allowed to coursework/cilium/.work/flows.txt. Do not change policy.

## Check

```bash
./coursework/cilium/lab.sh check E11
```

- Allowed
- Denied
- Forwarded evidence
- Dropped evidence

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E11`, then `./coursework/cilium/lab.sh solution E11`. 
