# E09 — Restrict egress to DNS

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E09 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create client-egress on allowed. Permit DNS and deny HTTP to web. Denied client remains unaffected.

## Check

```bash
./coursework/cilium/lab.sh check E09
```

- Policy
- DNS resolves
- HTTP blocked
- Other client still works

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E09`, then `./coursework/cilium/lab.sh solution E09`. 
