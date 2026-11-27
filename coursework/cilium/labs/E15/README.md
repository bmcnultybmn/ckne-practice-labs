# E15 — TLS termination

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E15 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create a self-signed certificate for web.ckne.test (SAN required), TLS Secret web-tls, Gateway secure with HTTPS 443, and web-route to web:80. Demonstrate HTTPS.

## Check

```bash
./coursework/cilium/lab.sh check E15
```

- TLS Secret
- HTTPS listener
- Route accepted
- HTTPS works

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E15`, then `./coursework/cilium/lab.sh solution E15`. 
