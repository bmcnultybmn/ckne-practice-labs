# DNS troubleshooting coursework — CKNE

**Killercoda users:** see the [separate Killercoda environment setup files](../../environments/killercoda/README.md) for preconfigured playgrounds. Do not run the Ubuntu/Kind bootstrap on an existing Killercoda cluster.

Twelve original labs. Progress from guided DNS lookups to independent troubleshooting. Use the same existing Kubernetes multi-node playground for all of them; no Docker, Kind, Cilium installation or cluster rebuild required. The tasks are original practice scenarios, not copies of paid Killercoda scenarios.

## Choose your playground

| Platform | Which environment to open | Suitable exercises |
|---|---|---|
| KodeKloud | [Kubernetes multi-node (latest)](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest) — two nodes, Canal CNI with Calico policy enforcement | D01–D12; recommended default |
| Killercoda | [Kubernetes playground](https://killercoda.com/playgrounds/scenario/kubernetes) — two kubeadm nodes, 2 GB RAM each | D01–D12; confirm policy enforcement for D09 |
| Killercoda CKNE course | [CKNE course](https://killercoda.com/course/ckne) → Playgrounds and Introduction → **Playground Two Nodes (Cilium)** | D01–D12; especially useful for comparing D09 with Cilium enforcement |

Do not launch the paid DNS Troubleshooting **scenario** to host these drills: it contains its own assessment fixtures. Use an empty playground instead. No Docker, Kind, cluster installation or changes to kube-system are needed for these 12 DNS labs.

The playground specifications are published by the providers; the coursework has not been run live in either platform. The DNS runner discovers the actual cluster domain instead of assuming cluster.local. A working DNS baseline, kubectl, bash, Git, Python 3, outbound image access and a policy-enforcing CNI for D09 are required.

## Complete first-time setup — both platforms

Open the chosen disposable playground and paste the following block into its control-plane terminal. If git or Python 3 is missing, install just those utilities on the disposable host (e.g. sudo apt-get update and sudo apt-get install -y git python3). Do not install a new CNI.

```bash
(
set -e
command -v git
command -v python3
command -v kubectl
kubectl config current-context
kubectl get nodes -o wide
kubectl -n kube-system get svc kube-dns
kubectl -n kube-system get pods -l k8s-app=kube-dns
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
./coursework/dns/lab.sh start D01 --yes
)
cd "$HOME/ckne-practice-labs"
./coursework/dns/lab.sh D01
```

Start creates the first fixture: web Deployment and Service, diagnostic client Deployment and peer Pod. It checks healthy baseline DNS and HTTP before applying each question's fault. Netshoot supplies dig, nslookup and curl inside the diagnostic pods; no host-side DNS utilities are necessary.

After performing the task, run:

```bash
./coursework/dns/lab.sh check D01
```

Next:
```bash
./coursework/dns/lab.sh start D02 --yes
./coursework/dns/lab.sh D02
./coursework/dns/lab.sh check D02
```

### Platform-specific notes

- KodeKloud: the advertised session is one hour and can be extended. Canal should enforce the Kubernetes NetworkPolicy used by D09.
- Killercoda: the standard playground is advertised with two 2 GB nodes; paid memberships offer longer sessions. On the CKNE Cilium playground, use the existing Cilium cluster unchanged. If D09's initial DNS restriction is not effective or the repair fails, inspect the actual resolver IP, DNS Service and CNI policy handling. The D09 question documents the potential NodeLocal DNS or Service DNAT difference.
- For D10–D11 the fixture uses the running CoreDNS Deployment's image to launch a separate local resolver. It does not restart or modify the real CoreDNS. An IPv4 Service DNS cluster using a typical kube-system/coredns Deployment is assumed.

Each start recreates only the owned coursework namespaces ckne-dns and ckne-dns-other. Wait for fixture images to pull. The client is a Deployment (use kubectl exec deploy/client); peer is a standalone diagnostic pod. If a setup failed, reset the current question. If baseline DNS fails, inspect the environment before starting the exercises.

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
