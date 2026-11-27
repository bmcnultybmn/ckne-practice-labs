# E10 — Diagnose a traffic drop

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E10 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Identify why allowed cannot reach web using Hubble. Repair web-access to allow only allowed. Do not remove it.

## Check

```bash
./coursework/cilium/lab.sh check E10
```

- Policy retained
- Allowed
- Denied

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E10`, then `./coursework/cilium/lab.sh solution E10`. 
