# D12 — Combined DNS and Service recovery

**Difficulty:** Exam-style

## Start

```bash
./coursework/dns/lab.sh start D12 --yes
```

**Starting state:** A user reports that client cannot reach http://web. Peer has a different symptom. More than one fault is present.

## Task

Restore DNS resolution and HTTP from client and peer. Keep client and web Deployments and existing Service. Investigate independently before looking at hints.

## Check

```bash
./coursework/dns/lab.sh check D12
```

- Client DNS policy restored
- No incorrect custom DNS settings
- Service selector and port correct
- Ready endpoints
- Client DNS resolves
- Client HTTP works
- Peer HTTP works

If stuck: `./coursework/dns/lab.sh hint D12` or `./coursework/dns/lab.sh solution D12`.
