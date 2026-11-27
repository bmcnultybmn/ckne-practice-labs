# E04 — Repair a broken Cilium policy

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E04 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

The existing web-access has a wrong source selector and port. Fix both without deleting it.

## Check

```bash
./coursework/cilium/lab.sh check E04
```

- Selector
- Port
- Allowed
- Denied

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E04`, then `./coursework/cilium/lab.sh solution E04`. 
