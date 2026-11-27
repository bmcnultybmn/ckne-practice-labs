# E01 — Recover Service connectivity

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E01 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Repair Service web without recreating the deployment. Its selector and target port are wrong. Restore TCP 80 HTTP and ready endpoints.

## Check

```bash
./coursework/cilium/lab.sh check E01
```

- Service config
- HTTP
- Ready endpoints

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E01`, then `./coursework/cilium/lab.sh solution E01`. 
