# E05 — Deny overrides allow

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E05 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

There is an existing broad allow policy. Add CiliumNetworkPolicy web-deny explicitly denying role=denied while retaining the existing policy.

## Check

```bash
./coursework/cilium/lab.sh check E05
```

- Original retained
- Deny exists
- Allowed
- Denied

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E05`, then `./coursework/cilium/lab.sh solution E05`. 
