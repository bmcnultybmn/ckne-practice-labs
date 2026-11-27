# E14 — Route only a path

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E14 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Gateway public exists. Create web-route matching PathPrefix /index.html and routing to web:80. Root must not route.

## Check

```bash
./coursework/cilium/lab.sh check E14
```

- Path
- Accepted
- Matching path
- Root no route

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E14`, then `./coursework/cilium/lab.sh solution E14`. 
