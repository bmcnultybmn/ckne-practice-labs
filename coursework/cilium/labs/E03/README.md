# E03 — Restrict web ingress

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E03 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create CiliumNetworkPolicy web-access. Only allowed can access web TCP 80; denied must time out. Keep labels.

## Check

```bash
./coursework/cilium/lab.sh check E03
```

- Policy exists
- Allowed
- Denied
- Labels unchanged

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E03`, then `./coursework/cilium/lab.sh solution E03`. 
