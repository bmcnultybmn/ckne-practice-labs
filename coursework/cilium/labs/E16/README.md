# E16 — Endpoint and identity investigation

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E16 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Record the web pod IP, its node, and allowed's numeric CiliumEndpoint identity. Enter each live value when prompted; do not modify cluster configuration.

## Check

```bash
./coursework/cilium/lab.sh check E16
```

- Web IP
- Web node
- Identity

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E16`, then `./coursework/cilium/lab.sh solution E16`. 
