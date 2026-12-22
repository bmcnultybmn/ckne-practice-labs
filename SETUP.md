# CKNE playground and setup guide

**Killercoda users:** see the [separate Killercoda environment setup files](environments/killercoda/README.md) for preconfigured playgrounds. Do not run the Ubuntu/Kind bootstrap on an existing Killercoda cluster.

For supplemental Egress Gateway exercises 01–06, see the [six dedicated question pages and one-command setups](exam-revision/egress-gateway/README.md).

## 1. Choose the playground

| Code | KodeKloud playground | Exercises | What to do |
|---|---|---|---|
| K8S | [Kubernetes multi-node (latest)](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest) | 03, 06, 08, 09, 10 | Reuse existing cluster; do not install Docker or replace its CNI. |
| VM | [Ubuntu 24.04](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) | 01, 02, 04, 05, 07, 11–18, 20, 22 | Use one disposable host with Docker/Kind and sufficient privileges; the scripts create the Kubernetes nodes as containers. |
| MESH | [Istio playground](https://kodekloud.com/playgrounds/playground-k8s-with-istio) | 19, 21 | Reuse a sidecar-mode Istio cluster; lab 21 needs extra tracing components. |

**Important:** KodeKloud listings were checked, but live playground compatibility and account entitlements have not been verified. The Ubuntu playground is a candidate host, not a confirmed working Kind/Cilium environment. If Docker, eBPF or kernel permissions prevent setup, use a disposable Ubuntu VM with full kernel access instead. Suggested starting resources: 4 vCPU / 8 GB RAM for one cluster and 8 vCPU / 16 GB for two. See [technical environment notes](environments/README.md).

## 2. Exercise-by-exercise lookup

Run the profile command from the repository root before the lab setup command. Reuse an environment for subsequent labs with the same profile, but always clean up the previous exercise first.

| Lab | Topic | Playground | Profile command | Setup command | Extra prerequisite / caution |
|---|---|---|---|---|---|
| 01 | Cilium installation | VM | `./lab.sh env bare --yes` | `./lab.sh setup 01 --yes` | Cluster intentionally has no CNI; nodes may be NotReady. |
| 02 | IPAM and CIDR | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 02 --yes` | Cilium baseline. |
| 03 | Packet troubleshooting | K8S | `./lab.sh env standard --yes` | `./lab.sh setup 03 --yes` | Packet capture requires suitable permissions/tools. |
| 04 | Pod connectivity | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 04 --yes` | Cilium baseline. |
| 05 | Multus secondary interfaces | VM | `./lab.sh env multus --yes` | `./lab.sh setup 05 --yes` | Dedicated cluster with Multus; verify required secondary CNI plugin. |
| 06 | Layer 4 Services | K8S | `./lab.sh env standard --yes` | `./lab.sh setup 06 --yes` | Existing Kubernetes cluster. |
| 07 | kube-proxy replacement | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 07 --yes` | Cluster-level exercise; baseline already uses replacement. |
| 08 | CoreDNS | K8S | `./lab.sh env standard --yes` | `./lab.sh setup 08 --yes` | Modifies cluster DNS; run cleanup. |
| 09 | Service troubleshooting | K8S | `./lab.sh env standard --yes` | `./lab.sh setup 09 --yes` | Recommended first exercise. |
| 10 | Endpoints and readiness | K8S | `./lab.sh env standard --yes` | `./lab.sh setup 10 --yes` | Existing Kubernetes cluster. |
| 11 | Gateway API | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 11 --yes` | Gateway API CRDs supplied; host access may require port forwarding. |
| 12 | Inference routing | VM | `./lab.sh env inference --yes` | `./lab.sh setup 12 --yes` | **Extra setup:** compatible inference controller and endpoint picker required. |
| 13 | BGP advertisements | VM | `./lab.sh env bgp --yes` | `./lab.sh setup 13 --yes` | **Extra setup:** external FRRouting peer required. |
| 14 | Egress gateways | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 14 --yes` | Egress feature enabled by profile. |
| 15 | ClusterMesh | VM | `./lab.sh env multicluster --yes` | `./lab.sh setup 15 --yes` | Two clusters; needs more RAM and working inter-cluster networking. |
| 16 | Network policies | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 16 --yes` | Cilium baseline. |
| 17 | WireGuard encryption | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 17 --yes` | Host kernel needs WireGuard support; cluster-wide change. |
| 18 | Gateway TLS | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 18 --yes` | OpenSSL required. |
| 19 | Istio authentication/authorisation | MESH | `./lab.sh env istio --yes` | `./lab.sh setup 19 --yes` | Sidecar mode required. |
| 20 | Prometheus network metrics | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 20 --yes` | Baseline exposes metrics; see lab question for collection requirements. |
| 21 | Distributed tracing | MESH | `./lab.sh env istio --yes` | `./lab.sh setup 21 --yes` | **Extra setup:** tracing demo and telemetry collector required. |
| 22 | Hubble traffic auditing | VM | `./lab.sh env cilium --yes` | `./lab.sh setup 22 --yes` | Hubble relay enabled by profile; check CLI availability. |

## 3. First-time setup

### K8S: Kubernetes multi-node

Open the playground and run:

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
./lab.sh preflight
./lab.sh env standard --yes
./lab.sh setup 09 --yes
./lab.sh question 09
./lab.sh check 09
```

Requires git, Python 3, kubectl and a ready cluster. If git or Python is missing, install only those tools if the sandbox allows it. Do not run the Ubuntu bootstrap on an existing managed cluster.

### VM: Ubuntu with Docker and Kind

Use a dedicated disposable Ubuntu host. For the multi-node Ubuntu playground, run everything on one host with enough resources; do not run the bootstrap separately on each host.

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env cilium --yes
./lab.sh setup 16 --yes
./lab.sh question 16
./lab.sh check 16
```

The install script attempts to install Docker, Kind, kubectl, Helm and Cilium CLI. Use a root shell or a user with working Docker access. If git is missing, install it first. If Docker or the required kernel features are unavailable, stop and move to a suitable VM. Use the exact profile from the table (e.g. bare for 01); do not create every cluster at once. ClusterMesh needs two Kind clusters, not the standard KodeKloud multi-cluster playground.

### MESH: Istio playground

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
./lab.sh preflight
./lab.sh env istio --yes
./lab.sh setup 19 --yes
./lab.sh question 19
./lab.sh check 19
```

Verify Istio sidecar mode and the installed versions. Lab 21 requires additional tracing infrastructure; follow its individual question and hints.

## 4. During and after every lab

Replace 09 with the exercise number:

```bash
./lab.sh question 09
./lab.sh check 09 --verbose
./lab.sh hint 09
./lab.sh solution 09
./lab.sh cleanup 09 --yes
```

Only use cleanup after finishing the exercise, on the same context. For a failed setup that left its namespace, use `./lab.sh reset 09 --yes` once prerequisites are fixed. Before moving to a different profile, check `kubectl config current-context`. Do not delete other clusters; delete only your own disposable Kind cluster when no longer needed, for example `kind delete cluster --name ckne-cilium`.

On later sessions, use `git pull --ff-only` in an existing clone before setup. Fresh playgrounds require a fresh clone.

**Validation:** these are intended setup recipes for the development release, not live-tested compatibility claims. For labs 12, 13 and 21, the profile is only the base infrastructure; see the individual exercise instructions for remaining dependencies.
