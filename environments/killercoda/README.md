# Killercoda environment setup — CKNE

Separate environment recipes for the preconfigured Killercoda playgrounds. These do not replace the existing [KodeKloud / Kind setup guide](../README.md). No Docker installation, Kind creation, CNI replacement or Helm upgrades are performed by these recipes.

Open [Killercoda CKNE](https://killercoda.com/course/ckne) → Playgrounds and Introduction. Provider catalogue: https://killercoda.com/ckne. Use an empty disposable playground, not a paid assessment scenario with existing faults.

## Main Cilium coursework — copy/paste

Open **Playground Two Nodes (Cilium)**. From its terminal:

```bash
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
source environments/killercoda/cilium.sh --yes
```

The setup is read-only and binds CKNE_COURSE_CONTEXT to the current cluster for the coursework runner. Run the profile again in each new terminal, or after opening a new playground. Only use --yes in a disposable training cluster. Use bash, Git, kubectl and Python 3. If a utility is missing, install only that utility if the provider permits.

Then start your current question (F01 shown; substitute F14 or another question as appropriate):

```bash
./coursework/cilium/lab.sh start F01 --yes
./coursework/cilium/lab.sh F01
./coursework/cilium/lab.sh check F01
```

The setup profile itself does not reset your exercises. Only the separate coursework runner starts/resets the lab fixture.

## DNS coursework

Open **Playground Two Nodes (Cilium)** or the [standard Kubernetes playground](https://killercoda.com/playgrounds/scenario/kubernetes). Clone/update the repo as above, then:

```bash
source environments/killercoda/dns.sh --yes
./coursework/dns/lab.sh start D01 --yes
./coursework/dns/lab.sh D01
./coursework/dns/lab.sh check D01
```

## Profile lookup

| Profile file | Playground to open | Coursework / limitations |
|---|---|---|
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

After cloning/updating, run the relevant profile from the repository root, e.g.:

```bash
source environments/killercoda/hubble.sh --yes
source environments/killercoda/gateway.sh --yes
```

These are examples of different profile commands; choose only the one you need. They are not steps to run all at once.

### ClusterMesh (two clusters)

```bash
kubectl config get-contexts
source environments/killercoda/clustermesh.sh --yes CONTEXT1 CONTEXT2
```

Replace the placeholders with the two actual context names. If the playground provides separate terminals/kubeconfigs, inspect each cluster separately. The script does not merge kubeconfigs, rename contexts or connect clusters. Use the provider's own connection instructions for now.

## Compatibility and original exercises

- The Cilium F/E and DNS D coursework runners already support existing disposable clusters; the Cilium runner requires the context opt-in and owns only its labelled ckne-course namespace.
- F01–F50 / E01–E20 are not guaranteed to work unchanged on every playground. Features and versions vary. The profiles only inspect prerequisites; a successful check is not proof that all labs work. For example, Helm release name, Kubernetes IPAM, node CIDRs, Hubble, Gateway API, Envoy/L7 proxy and metrics may differ.
- The original 22 exercises retain their existing setup/cleanup and context safeguards. Some hardcode Kind names, use Docker targets, modify cluster-wide features or assume a particular version. Do not bypass those guards on a Killercoda cluster. The profile lookup identifies candidate environments, not automatically ported exercises.
- BGP, egress, Multus, inference and WireGuard scripts are readiness/inspection recipes, not installations. Where prerequisites are missing, use a suitable dedicated environment or adapt the lab explicitly.
- No-K8s playground: use the provider's installation guidance. The bare profile here only inspects host prerequisites. Do not run the Kind bootstrap there unless you have verified a full compatible VM and explicitly want nested Kind.
- The KodeKloud Ubuntu environment tested previously denied BPFFS mounting; use preconfigured Cilium on Killercoda rather than retrying the same Kind installation.
- Validation: profile names are based on the provider's published course catalogue. The scripts are new and have not been live-tested across all Killercoda playgrounds. The user has reached the Cilium identity drills on the existing coursework runner; that does not validate the new profile scripts or later exercises.

When a profile returns BLOCKED, inspect the missing capability or use the corresponding playground. Do not reinstall the CNI to make a checker pass.
