# E06 — L7 allowlist

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E06 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create web-access allowing only GET /index.html from allowed. GET / returns 403. Denied cannot reach web.

## Check

```bash
./coursework/cilium/lab.sh check E06
```

- Policy
- Path permitted
- Root denied
- Other client blocked

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E06`, then `./coursework/cilium/lab.sh solution E06`. 
