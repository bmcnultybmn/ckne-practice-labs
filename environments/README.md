# Choose an environment

For direct KodeKloud playground links and commands for each of the 22 exercises, start with the [setup guide](../SETUP.md).

Only use disposable training infrastructure. `./lab.sh env PROFILE --yes` is explicit permission to modify the sandbox. Never run cluster-wide exercises in production or shared clusters. Each lab gets its own `ckne-NN` namespace; run cleanup before switching contexts. Do not run multiple cluster-wide labs simultaneously.

| Profile | Host | Exercises |
|---|---|---|
| standard | KodeKloud Kubernetes multi-node (existing context) | 03, 06, 08, 09, 10 |
| bare | Ubuntu + Docker + Kind, no CNI, kube-proxy retained | 01 |
| cilium | Ubuntu + Docker + Kind, Cilium and Gateway API, Hubble | 02, 04, 07, 11, 14, 16, 17, 18, 20, 22 |
| multus | Separate Cilium Kind cluster with Multus thick plugin | 05 |
| bgp | Separate Cilium Kind cluster with BGP enabled + external FRR | 13 |
| multicluster | Two Kind clusters with unique CIDRs, Cilium cluster IDs | 15 |
| inference | Separate Cilium cluster as baseline; compatible inference gateway/EPP required | 12 |
| istio | Existing sidecar-mode Istio playground; add tracing for 21 | 19, 21 |

These are eight named configurations, but only three host types: a Kubernetes playground, an Ubuntu VM with Docker, and an Istio playground. Bare, Multus, BGP, inference and multicluster are variants of the Kind host. The Ubuntu host should have root access, working outbound internet and a kernel that supports eBPF, cgroup v2 and WireGuard. As a starting estimate allow 4 vCPU / 8 GB RAM for one 3-node cluster and 8 vCPU / 16 GB RAM for two; actual requirements vary. Avoid keeping multiple clusters running on a small VM.

On a fresh Ubuntu **disposable VM** install dependencies using `bash environments/install-ubuntu.sh` (uses sudo when non-root). On KodeKloud check `./lab.sh preflight` first; Docker privilege restrictions or lack of kernel features may require a real VM instead. Do not reinstall Docker on a managed Kubernetes playground. Install Cilium CLI separately via its official instructions if it was unavailable or blocked. `./lab.sh env standard --yes` uses the existing context, not a new cluster.

Example: `./lab.sh env cilium --yes` then `./lab.sh setup 16 --yes`. For cleanup after all exercises on a dedicated host: `kind delete cluster --name ckne-cilium` (repeat only for the specific ckne cluster names you created). For an equivalent custom sandbox, set `CKNE_ALLOW_CUSTOM_CONTEXT=1` after checking the active context. Some exercises have hard-coded Kind context names; those require the supplied profile or script changes.

## Validation limits and references

The baseline version pins are a proposed compatible set, not a tested matrix. This release was statically checked but not run against a live Kubernetes API. Inference requires a compatible controller and EPP (not supplied by the Cilium bootstrap), BGP needs an external FRR peer, and tracing needs a demo and telemetry collector. The checker reports incomplete work; inspect README for partial or manual criteria. Some advanced resources/API fields depend on the installed component versions.

- Cilium Kind: https://docs.cilium.io/en/stable/installation/kind/
- Cilium CLI: https://docs.cilium.io/en/stable/gettingstarted/k8s-install-default/
- ClusterMesh: https://docs.cilium.io/en/stable/network/clustermesh/setup/
- Egress gateway: https://docs.cilium.io/en/stable/network/egress-gateway/
- BGP: https://docs.cilium.io/en/stable/network/bgp-control-plane/
- Inference: https://gateway-api-inference-extension.sigs.k8s.io/guides/
- Istio tracing: https://istio.io/latest/docs/tasks/observability/distributed-tracing/
