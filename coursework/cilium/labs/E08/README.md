# E08 — Repair DNS egress

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E08 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

The allowed client's egress policy permits web TCP 80 but breaks DNS. Retain web permission and allow CoreDNS on port 53 TCP/UDP.

## Check

```bash
./coursework/cilium/lab.sh check E08
```

- Policy retained
- DNS resolves
- Service HTTP

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E08`, then `./coursework/cilium/lab.sh solution E08`. 
