# E02 — Expose two ports

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E02 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create internal Service internal on 8080 and NodePort external on 80 -> 80, nodePort 30081. Both select web.

## Check

```bash
./coursework/cilium/lab.sh check E02
```

- Internal config
- NodePort config
- NodePort number
- Internal HTTP

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E02`, then `./coursework/cilium/lab.sh solution E02`. 
