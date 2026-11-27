# E20 — Combined service and security recovery

**Exam-style challenge (independent)**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start E20 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Restore broken web Service selector and targetPort. Repair existing web-access to allow only role=allowed on TCP 80. Verify ready endpoints and both traffic outcomes.

## Check

```bash
./coursework/cilium/lab.sh check E20
```

- Service
- Ready endpoints
- Policy
- Allowed
- Denied

Attempt without hints first. If stuck: `./coursework/cilium/lab.sh hint E20`, then `./coursework/cilium/lab.sh solution E20`. 
