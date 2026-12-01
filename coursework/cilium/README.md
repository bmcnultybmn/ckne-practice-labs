# Cilium coursework — CKNE practice

**Killercoda users:** see the [separate Killercoda environment setup files](../../environments/killercoda/README.md) for preconfigured playgrounds. Do not run the Ubuntu/Kind bootstrap on an existing Killercoda cluster.

**50 guided labs + 20 original exam-style challenges.** This is the practical learning path; the older cilium-labs folder is the prototype, and the original 22 exercises remain separate assessments. Start F01 and progress in numerical order. No theory lectures or timer for guided labs. The exam-style questions are not real exam questions.

## Setup once — choose an environment

### Option A: Killercoda preconfigured Cilium (recommended after the KodeKloud BPF mount failure)

Open the [Killercoda CKNE course](https://killercoda.com/course/ckne), then Playgrounds and Introduction → Playground Two Nodes (Cilium). Use the existing disposable cluster, not an assessment scenario. No Kind, Docker or CNI replacement required. The full setup uses the existing Helm-managed release to enable Hubble, Gateway API and metrics.

From its control-plane terminal:
```bash
kubectl get nodes
kubectl -n kube-system get ds cilium
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
source environments/killercoda/cilium-full.sh --yes
./coursework/cilium/lab.sh start F01 --yes
./coursework/cilium/lab.sh F01
./coursework/cilium/lab.sh check F01
```

If already cloned, use `cd ~/ckne-practice-labs && git pull --ff-only` instead of cloning again. Source the full setup again in each new terminal (it skips the Helm update when the required features are configured). Only set it on a disposable Cilium training cluster. The runner verifies the selected context and Cilium DaemonSet, creates its own labelled namespace, and refuses to delete unowned namespaces on existing clusters.

F01 only asks you to identify the existing Cilium DaemonSet namespace; the shared fixture is created for later drills. The first basic exercises should work with a healthy Cilium cluster, but exact feature configuration varies by playground. Helm release checks, Kubernetes IPAM/node CIDRs, Hubble, Gateway API, metrics and L7 proxy labs may need a different preconfigured playground or additional adaptation. The full profile preserves the installed chart version and existing values; it does not reinstall Cilium. The inspection-only cilium.sh profile is still available. External playground support is not yet live-tested.

### Option B: Dedicated Kind on a full disposable Ubuntu VM

Open the [Ubuntu playground / full VM setup instructions](../../environments/README.md) and create the **cilium** profile. Reuse the working kind-ckne-cilium context; do not rebuild between labs. This coursework needs Cilium, Gateway API, Hubble and metrics from that profile, not the bare profile. The KodeKloud Ubuntu playground tested by the user denied BPFFS mounts; use a full disposable VM for this option.

From the repo root:
```bash
git pull --ff-only
./coursework/cilium/lab.sh start F01 --yes
./coursework/cilium/lab.sh F01
./coursework/cilium/lab.sh check F01
```

For the next lab:
```bash
./coursework/cilium/lab.sh start F02 --yes
./coursework/cilium/lab.sh F02
./coursework/cilium/lab.sh check F02
```

Each start prepares an independent fixture in namespace ckne-course, reusing the healthy cluster and, after a read-only lab, the existing fixture. Starting a new lab after a configuration lab deletes/recreates only ckne-course. It does NOT install/uninstall Cilium. Do not store your own workloads there. Guided labs show exact commands; observation labs prompt for live answers; configuration checks inspect actual state or make test HTTP requests. For exam tasks, use hint/solution only after trying:
```bash
./coursework/cilium/lab.sh hint E01
./coursework/cilium/lab.sh solution E01
./coursework/cilium/lab.sh reset E01 --yes
./coursework/cilium/lab.sh cleanup --yes
```

Commands are written from the repository root. Use native `kubectl`, `cilium-dbg`, and `hubble` commands for all learning tasks. To inspect an agent, use `kubectl -n ckne-course get pod allowed -o wide` (or the relevant workload), then `kubectl -n kube-system get pods -l k8s-app=cilium -o wide` to find the agent on the same node. Run the command with `kubectl -n kube-system exec CILIUM_POD_NAME -c cilium-agent -- COMMAND`, replacing the placeholders. The lab runner is for setup, displaying tasks, hints and solutions, checking and cleanup; its internal helper is retained for compatibility, not as an exam command. A checker may need a few seconds after policy/Gateway changes; rerun it rather than resetting. A missing component may report BLOCKED or TODO; inspect the error.

## All 70 questions

| ID | Skill | Mode |
|---|---|---|
| [F01](labs/F01/README.md) | Find Cilium | Guided |
| [F02](labs/F02/README.md) | Count the ready agents | Guided |
| [F03](labs/F03/README.md) | Find the operator | Guided |
| [F04](labs/F04/README.md) | Find the Helm release | Guided |
| [F05](labs/F05/README.md) | Read the chart version | Guided |
| [F06](labs/F06/README.md) | Read IPAM mode | Guided |
| [F07](labs/F07/README.md) | Find kube-proxy replacement | Guided |
| [F08](labs/F08/README.md) | Find the web pod IP | Guided |
| [F09](labs/F09/README.md) | Find the web pod node | Guided |
| [F10](labs/F10/README.md) | Find its node CIDR | Guided |
| [F11](labs/F11/README.md) | Find the Cilium agent for a node | Guided |
| [F12](labs/F12/README.md) | Find a CiliumEndpoint | Guided |
| [F13](labs/F13/README.md) | Read security identity | Guided |
| [F14](labs/F14/README.md) | Inspect endpoint state | Guided |
| [F15](labs/F15/README.md) | Find Service IP | Guided |
| [F16](labs/F16/README.md) | Find Service backend | Guided |
| [F17](labs/F17/README.md) | Inspect the Cilium service table | Guided |
| [F18](labs/F18/README.md) | Inspect BPF load balancing | Guided |
| [F19](labs/F19/README.md) | Create a ClusterIP Service | Guided |
| [F20](labs/F20/README.md) | Create an alternate Service port | Guided |
| [F21](labs/F21/README.md) | Repair a selector | Guided |
| [F22](labs/F22/README.md) | Repair a target port | Guided |
| [F23](labs/F23/README.md) | Test HTTP | Guided |
| [F24](labs/F24/README.md) | Kubernetes ingress policy | Guided |
| [F25](labs/F25/README.md) | Cilium ingress policy | Guided |
| [F26](labs/F26/README.md) | Invert a source selector | Guided |
| [F27](labs/F27/README.md) | Fix an ingress port | Guided |
| [F28](labs/F28/README.md) | Explicit deny policy | Guided |
| [F29](labs/F29/README.md) | Remove policy restriction | Guided |
| [F30](labs/F30/README.md) | HTTP method and path policy | Guided |
| [F31](labs/F31/README.md) | Change HTTP path | Guided |
| [F32](labs/F32/README.md) | Egress and DNS | Guided |
| [F33](labs/F33/README.md) | Restore missing DNS permission | Guided |
| [F34](labs/F34/README.md) | DNS-only egress | Guided |
| [F35](labs/F35/README.md) | Hubble status | Guided |
| [F36](labs/F36/README.md) | Observe forwarded flows | Guided |
| [F37](labs/F37/README.md) | Filter flows by namespace | Guided |
| [F38](labs/F38/README.md) | Filter by source pod | Guided |
| [F39](labs/F39/README.md) | Filter by destination pod | Guided |
| [F40](labs/F40/README.md) | Find a dropped flow | Guided |
| [F41](labs/F41/README.md) | Repair policy using Hubble | Guided |
| [F42](labs/F42/README.md) | Find GatewayClass | Guided |
| [F43](labs/F43/README.md) | Create a Gateway listener | Guided |
| [F44](labs/F44/README.md) | Create HTTPRoute | Guided |
| [F45](labs/F45/README.md) | Repair HTTPRoute backend | Guided |
| [F46](labs/F46/README.md) | Read Gateway route status | Guided |
| [F47](labs/F47/README.md) | Read agent metrics | Guided |
| [F48](labs/F48/README.md) | Inspect WireGuard configuration | Guided |
| [F49](labs/F49/README.md) | Inspect BGP and egress API resources | Guided |
| [F50](labs/F50/README.md) | Inspect DNS and FQDN policy schema | Guided |
| [E01](labs/E01/README.md) | Recover Service connectivity | Independent |
| [E02](labs/E02/README.md) | Expose two ports | Independent |
| [E03](labs/E03/README.md) | Restrict web ingress | Independent |
| [E04](labs/E04/README.md) | Repair a broken Cilium policy | Independent |
| [E05](labs/E05/README.md) | Deny overrides allow | Independent |
| [E06](labs/E06/README.md) | L7 allowlist | Independent |
| [E07](labs/E07/README.md) | Repair an L7 rule | Independent |
| [E08](labs/E08/README.md) | Repair DNS egress | Independent |
| [E09](labs/E09/README.md) | Restrict egress to DNS | Independent |
| [E10](labs/E10/README.md) | Diagnose a traffic drop | Independent |
| [E11](labs/E11/README.md) | Collect drop evidence | Independent |
| [E12](labs/E12/README.md) | Gateway and route from scratch | Independent |
| [E13](labs/E13/README.md) | Repair wrong Gateway route | Independent |
| [E14](labs/E14/README.md) | Route only a path | Independent |
| [E15](labs/E15/README.md) | TLS termination | Independent |
| [E16](labs/E16/README.md) | Endpoint and identity investigation | Independent |
| [E17](labs/E17/README.md) | Service data-plane investigation | Independent |
| [E18](labs/E18/README.md) | Metrics investigation | Independent |
| [E19](labs/E19/README.md) | FQDN and DNS visibility policy | Independent |
| [E20](labs/E20/README.md) | Combined service and security recovery | Independent |

## Specialist follow-on (separate profiles, already in the repository)

The 70 new questions focus on the one-cluster core. For actual installation, BGP, ClusterMesh, egress gateway and WireGuard configuration, use the existing [full exercises](../../exercises) 01, 13, 15, 14 and 17 after the guided track. F48–50 introduce settings and APIs but do not configure those features. Multus, Istio and inference are separate. Gateway TLS needs openssl. L7 and FQDN exercises need working Cilium proxy support; E19 is configuration-only. Hubble text evidence is pattern-based; NodePort external reachability and certificate trust require manual validation.

## Validation

Development coursework: not live-tested in KodeKloud. Version-dependent Cilium commands/status fields, Gateway Service naming, Hubble output and metrics access need confirmation. The current Cilium documentation is the reference: https://docs.cilium.io/en/stable/cheatsheet/ and https://docs.cilium.io/en/stable/security/policy/layer7/. The runner only touches its dedicated namespace; checks are not a guarantee of exam readiness. Keep private keys and generated evidence untracked.
