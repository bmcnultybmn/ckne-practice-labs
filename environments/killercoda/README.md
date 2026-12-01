# Killercoda environment setup — CKNE

Separate environment recipes for the preconfigured Killercoda playgrounds. These do not replace the existing [KodeKloud / Kind setup guide](../README.md). No Docker installation, Kind creation or CNI replacement. The explicit cilium-full.sh profile updates features in the existing Helm release without changing the chart version; all other profiles remain inspection-only.

Open [Killercoda CKNE](https://killercoda.com/course/ckne) → Playgrounds and Introduction. Provider catalogue: https://killercoda.com/ckne. Use an empty disposable playground, not a paid assessment scenario with existing faults.

## START HERE — brand-new Killercoda session

Open the playground shown below. Paste its entire first block into the new terminal. No previous repository clone, environment variable or setup is assumed. These recipes use the already installed Kubernetes/Cilium and do not build Kind. Full setup enables Hubble, Gateway API and metrics on the disposable cluster and verifies readiness.

### A. Cilium coursework

**Open:** [Killercoda CKNE](https://killercoda.com/course/ckne) → Playground Two Nodes (Cilium).

**1. Paste once per new playground:**

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
source environments/killercoda/cilium-full.sh --yes
alias k=kubectl
```

**2. Start and display your exercise (F01 shown):**

```bash
./coursework/cilium/lab.sh start F01 --yes
./coursework/cilium/lab.sh F01
```

**3. Do the task, then check:**

```bash
./coursework/cilium/lab.sh check F01
```

**4. Next exercise:**

```bash
./coursework/cilium/lab.sh start F02 --yes
./coursework/cilium/lab.sh F02
```

Replace F01/F02 with your actual question ID, including E01–E20 for exam challenges. No need to clone again while the session is alive. The setup script sets the coursework context in the current shell; source it again in a new terminal. If it reports BLOCKED, stop and inspect the error before starting a lab.

### B. DNS coursework

**Open:** [standard Kubernetes playground](https://killercoda.com/playgrounds/scenario/kubernetes) or Playground Two Nodes (Cilium).

**1. Paste once per new playground:**

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
source environments/killercoda/dns.sh --yes
alias k=kubectl
```

**2. Start and display:**

```bash
./coursework/dns/lab.sh start D01 --yes
./coursework/dns/lab.sh D01
```

**3. After doing the task:**

```bash
./coursework/dns/lab.sh check D01
```

### C. Hubble coursework

**Open:** Playground Hubble on the CKNE course.

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
source environments/killercoda/hubble.sh --yes
alias k=kubectl
```

If the preflight succeeds, start F35:

```bash
./coursework/cilium/lab.sh start F35 --yes
./coursework/cilium/lab.sh F35
```

Check after doing the task with `./coursework/cilium/lab.sh check F35`. The agent-local Hubble CLI must be available for these checks.

### D. Gateway API coursework

**Open:** Playground Two Nodes (Cilium). Use the full setup to install missing Gateway API CRDs and enable its controller.

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
source environments/killercoda/cilium-full.sh --yes
alias k=kubectl
```

If preflight succeeds:

```bash
./coursework/cilium/lab.sh start F42 --yes
./coursework/cilium/lab.sh F42
```

Check after doing the task with `./coursework/cilium/lab.sh check F42`.

### E. Other environments

The table below lists the corresponding playground and profile. In a **new session**, clone the repository and enter it first:

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
```

Then source the chosen profile (e.g. `source environments/killercoda/istio-sidecar.sh --yes`). These specialist profiles are currently preflight/inspection only unless the table explicitly identifies compatible coursework. They do not automatically start the original 22 exercises.

### Already cloned in the same session?

```bash
cd ~/ckne-practice-labs
git pull --ff-only
```

Then source the relevant profile again. Do not clone a second copy.

## Profile lookup

| Profile file | Playground to open | Coursework / limitations |
|---|---|---|
| [cilium-full.sh](cilium-full.sh) | Playground Two Nodes (Cilium) | Explicit full setup: Hubble, Gateway API, agent metrics; requires deployed Helm release cilium 1.16–1.20. |
| [cilium.sh](cilium.sh) | Playground Two Nodes (Cilium) | Main Cilium coursework F01–F50 / E01–E20; feature-specific exceptions below. |
| [cilium-one-node.sh](cilium-one-node.sh) | Playground One Node (Cilium) | Single-node fallback for basic inspection and policies; not cross-node tests. |
| [dns.sh](dns.sh) | Playground Two Nodes (Cilium), or standard Kubernetes playground | DNS coursework D01–D12. |
| [hubble.sh](hubble.sh) | Playground Hubble | F35–F41, E10–E11; local agent Hubble command compatibility still needs verification. |
| [clustermesh.sh](clustermesh.sh) | Playground ClusterMesh | Inspect both clusters; original exercise 15 requires adaptation to actual context names. |
| [istio-sidecar.sh](istio-sidecar.sh) | Playground Istio Sidecar | Original exercise 19 candidate; validate sidecar mode and original runner context guard before use. |
| [istio-ambient.sh](istio-ambient.sh) | Playground Istio Ambient | Ambient mesh practice; not a substitute for original sidecar exercise 19. |
| [jaeger.sh](jaeger.sh) | Playground Jaeger | Tracing practice; original exercise 21 assumes its own demo/collector, not automatically compatible. |
| [helm.sh](helm.sh) | Playground Helm | Helm practice; F04–F05 if installed release is named cilium. |
| [tcpdump.sh](tcpdump.sh) | Playground tcpdump | Packet capture; original exercise 03 candidate. |
| [ip-iptables.sh](ip-iptables.sh) | Playground ip and iptables | Linux networking inspection and practice. |
| [bare.sh](bare.sh) | Playground No K8s Two Nodes | Host prerequisites only; original installation exercise 01 expects named Kind cluster and existing Kubernetes, so not compatible as-is. |
| [gateway.sh](gateway.sh) | Playground Two Nodes (Cilium) | Gateway F42–F46 / E12–E15, only if GatewayClass cilium and CRDs exist. |
| [metrics.sh](metrics.sh) | Playground Two Nodes (Cilium) or Playground Hubble | F47 / E18, only if agent Prometheus endpoint is enabled. |
| [bgp.sh](bgp.sh) | Playground Two Nodes (Cilium) | Readiness inspection only; original 13 still needs BGP enabled and external FRR peer. |
| [egress.sh](egress.sh) | Playground Two Nodes (Cilium) | Readiness inspection only; original 14 still needs feature enabled and dedicated external target. |
| [multus.sh](multus.sh) | Playground Two Nodes (Cilium) | Readiness inspection only; original 05 still needs Multus and secondary CNI plugins. |
| [inference.sh](inference.sh) | Playground Two Nodes (Cilium) | Readiness inspection only; original 12 still needs compatible controller, inference CRDs and endpoint picker. |
| [wireguard.sh](wireguard.sh) | Playground Two Nodes (Cilium) | Inspect encryption setting; original 17 needs compatible kernel and dedicated cluster configuration. |

### ClusterMesh (two clusters)

```bash
kubectl config get-contexts
source environments/killercoda/clustermesh.sh --yes CONTEXT1 CONTEXT2
```

Replace the placeholders with the two actual context names. If the playground provides separate terminals/kubeconfigs, inspect each cluster separately. The script does not merge kubeconfigs, rename contexts or connect clusters. Use the provider's own connection instructions for now.

## Compatibility and original exercises

- The Cilium F/E and DNS D coursework runners already support existing disposable clusters; the Cilium runner requires the context opt-in and owns only its labelled ckne-course namespace.
- F01–F50 / E01–E20 are not guaranteed to work unchanged on every playground. Features and versions vary. The full profile configures missing core features; the other profiles only inspect prerequisites; a successful check is not proof that all labs work. For example, Helm release name, Kubernetes IPAM, node CIDRs, Hubble, Gateway API, Envoy/L7 proxy and metrics may differ.
- The original 22 exercises retain their existing setup/cleanup and context safeguards. Some hardcode Kind names, use Docker targets, modify cluster-wide features or assume a particular version. Do not bypass those guards on a Killercoda cluster. The profile lookup identifies candidate environments, not automatically ported exercises.
- BGP, egress, Multus, inference and WireGuard scripts are readiness/inspection recipes, not installations. Where prerequisites are missing, use a suitable dedicated environment or adapt the lab explicitly.
- No-K8s playground: use the provider's installation guidance. The bare profile here only inspects host prerequisites. Do not run the Kind bootstrap there unless you have verified a full compatible VM and explicitly want nested Kind.
- The KodeKloud Ubuntu environment tested previously denied BPFFS mounting; use preconfigured Cilium on Killercoda rather than retrying the same Kind installation.
- Validation: profile names are based on the provider's published course catalogue. The scripts are new and have not been live-tested across all Killercoda playgrounds. The user has reached the Cilium identity drills on the existing coursework runner; that does not validate the new profile scripts or later exercises.

When a profile returns BLOCKED, inspect the missing capability or use the corresponding playground. Do not reinstall the CNI to make a checker pass.
