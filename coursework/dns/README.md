# DNS troubleshooting coursework — CKNE

Twelve original labs. Progress from guided DNS lookups to independent troubleshooting. Use the same existing Kubernetes multi-node playground for all of them; no Docker, Kind, Cilium installation or cluster rebuild required. The tasks are original practice scenarios, not copies of paid Killercoda scenarios.

## Start

Open the [KodeKloud Kubernetes multi-node playground](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). From its control-plane terminal (disposable training cluster only):

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
# In an existing clone, use git pull --ff-only instead.
./lab.sh env standard --yes
./coursework/dns/lab.sh start D01 --yes
./coursework/dns/lab.sh D01
./coursework/dns/lab.sh check D01
```

Next:
```bash
./coursework/dns/lab.sh start D02 --yes
./coursework/dns/lab.sh D02
./coursework/dns/lab.sh check D02
```

Each start recreates only the owned coursework namespaces ckne-dns and ckne-dns-other. It uses the existing DNS configuration and never modifies kube-system. Wait for fixture images to pull. The client is a Deployment (use kubectl exec deploy/client); peer is a standalone diagnostic pod. If a setup failed, reset the current question. The standard playground must have healthy cluster DNS, outbound image access and a policy-enforcing CNI for D09. Cluster domain is detected dynamically.

## Learning order

| Lab | Level | Skill |
|---|---|---|
| [D01](labs/D01/README.md) | Very easy | Inspect a pod's DNS settings |
| [D02](labs/D02/README.md) | Very easy | Resolve short and full Service names |
| [D03](labs/D03/README.md) | Very easy | Resolve a Service in another namespace |
| [D04](labs/D04/README.md) | Easy | Trace a DNS request to CoreDNS |
| [D05](labs/D05/README.md) | Easy | Understand headless Service DNS |
| [D06](labs/D06/README.md) | Easy troubleshooting | Repair a missing Service (NXDOMAIN) |
| [D07](labs/D07/README.md) | Easy troubleshooting | DNS resolves but HTTP fails |
| [D08](labs/D08/README.md) | Intermediate | Repair pod-specific DNS configuration |
| [D09](labs/D09/README.md) | Intermediate | Repair DNS blocked by NetworkPolicy |
| [D10](labs/D10/README.md) | Intermediate | Configure a custom CoreDNS alias |
| [D11](labs/D11/README.md) | Exam-style | Diagnose broken CoreDNS forwarding |
| [D12](labs/D12/README.md) | Exam-style | Combined DNS and Service recovery |

D01–D05: follow along. D06–D10: try first, then consult the guided commands. D11–D12: no commands in the question; use hints only if stuck.

## Repeat and check
```bash
./coursework/dns/lab.sh hint D09
./coursework/dns/lab.sh solution D09
./coursework/dns/lab.sh reset D09 --yes
./coursework/dns/lab.sh cleanup --yes
```

Checkers validate actual queries, configuration and HTTP. Some prompt for answers based on live cluster state. PASS is satisfied, TODO is not yet satisfied, BLOCKED indicates unavailable input or prerequisite. Re-run after waiting for changes to converge. No answer files needed. Clean up after completing the track.

## Troubleshooting routine

1. Read the affected pod's /etc/resolv.conf.
2. Compare a known-good pod and query the short/FQDN names with dig or nslookup.
3. Distinguish NXDOMAIN, SERVFAIL and query timeout. Test UDP and TCP.
4. Check kube-dns Service, endpoints, CoreDNS pods/logs/Corefile.
5. If the name resolves, investigate Service selector, port and EndpointSlices.
6. If only one pod is affected, check dnsPolicy, dnsConfig and egress policy.

D10–D11 use an isolated CoreDNS instance to safely learn Corefile configuration and forwarding; they do not simulate a full cluster-wide DNS outage. D09 can be CNI/NodeLocal-DNS dependent; the checker is behavioural. For a cluster-wide custom hostname exercise, use the original [exercise 08](../../exercises/08-coredns/README.md) on a disposable cluster after finishing this track. Development release: not live-tested on KodeKloud. Estimated first pass: 2–3 hours excluding environment issues; repeat difficult labs without guidance.
