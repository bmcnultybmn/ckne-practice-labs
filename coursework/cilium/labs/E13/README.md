# E13 — Repair wrong Gateway route

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E13 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Gateway public exists; HTTPRoute web-route references missing Service. Correct backend and port.

## Check

```bash
./coursework/cilium/lab.sh check E13
```

- Backend
- Gateway class and listener
- HTTPRoute accepted
- Gateway serves HTTP

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E13`, then `./coursework/cilium/lab.sh solution E13`. 
