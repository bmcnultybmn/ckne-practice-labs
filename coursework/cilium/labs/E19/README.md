# E19 — FQDN and DNS visibility policy

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E19 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create CiliumNetworkPolicy client-egress selecting allowed. Permit DNS queries to CoreDNS for example.com and allow destination IPs learned for example.com. Inspect the policy; external connectivity depends on the sandbox.

## Check

```bash
./coursework/cilium/lab.sh check E19
```

- Endpoint selector
- DNS match
- FQDN match

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E19`, then `./coursework/cilium/lab.sh solution E19`. 
