# E12 — Gateway and route from scratch

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E12 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create Gateway public, class cilium, HTTP 80. Create web-route on / forwarding to web:80. Verify acceptance and traffic.

## Check

```bash
./coursework/cilium/lab.sh check E12
```

- Gateway class and listener
- HTTPRoute accepted
- Gateway serves HTTP

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E12`, then `./coursework/cilium/lab.sh solution E12`. 
