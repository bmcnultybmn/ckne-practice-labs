# E17 — Service data-plane investigation

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E17 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create Service alternate TCP 8080 -> 80. Confirm the frontend is present in Cilium service table and HTTP succeeds.

## Check

```bash
./coursework/cilium/lab.sh check E17
```

- Service config
- Cilium frontend
- HTTP

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E17`, then `./coursework/cilium/lab.sh solution E17`. 
