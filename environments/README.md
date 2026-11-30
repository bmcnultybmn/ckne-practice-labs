# Environment setup — complete copy-and-paste recipes

**Killercoda users:** see the [separate Killercoda environment setup files](killercoda/README.md) for preconfigured playgrounds. Do not run the Ubuntu/Kind bootstrap on an existing Killercoda cluster.

Choose the profile for your exercise, open the matching playground, then paste the setup block for that profile. These recipes use the repository's existing [Ubuntu dependency installer](install-ubuntu.sh), [cluster bootstrap](bootstrap.sh) and [version pins](versions.env); there is no need to assemble the cluster yourself. See [SETUP.md](../SETUP.md) for all 22 exercise mappings and the [recommended study order](../README.md#recommended-study-order--all-22-exercises).

**Only use disposable training infrastructure.** The commands create or modify clusters, install packages and may change networking. Do not run them against a work/production cluster. Never install Docker on a managed Kubernetes playground.

## Quick lookup

| Profile | Playground | Exercises |
|---|---|---|
| [standard](#1-standard-kubernetes--standard) | Kubernetes multi-node | 03, 06, 08, 09, 10 |
| [bare](#2-bare-kubernetes--install-cilium-yourself--bare) | Ubuntu 24.04 / VM | 01 |
| [cilium](#3-cilium--main-networking-environment--cilium) | Ubuntu 24.04 / VM | 02, 04, 07, 11, 14, 16, 17, 18, 20, 22 |
| [multus](#4-multus--secondary-pod-networks--multus) | Ubuntu 24.04 / VM | 05 |
| [bgp](#5-bgp--cilium-routing--bgp) | Ubuntu 24.04 / VM | 13 |
| [multicluster](#6-clustermesh--two-cilium-clusters--multicluster) | Ubuntu VM preferred | 15 |
| [istio](#7-istio--service-mesh--istio) | Istio | 19, 21 |
| [inference](#8-inference--gateway-api-model-routing--inference) | Ubuntu 24.04 / VM | 12 |

## Before you start

- **Standard and Istio:** use the existing cluster and its existing terminal. Git, Python 3 and kubectl are required; install only missing utilities if the playground permits.
- **Ubuntu profiles:** use one disposable host even when opening the multi-node Ubuntu playground. Kind creates its own Kubernetes nodes as containers. Root access, outbound internet, working Docker, eBPF/cgroup v2 support and WireGuard for lab 17 are needed. A reasonable starting estimate is 4 vCPU / 8 GB RAM for one cluster, 8 vCPU / 16 GB for two. Actual needs vary.
- Run the Ubuntu setup in a root shell (`sudo -i` if necessary), and keep using that shell so Docker and kubeconfig access remain consistent.
- Each block uses a subshell with `set -e` so a failed command stops the setup without closing your interactive terminal. The clone lives at `$HOME/ckne-practice-labs`. Existing clones are updated with a fast-forward-only pull; uncommitted changes may need attention.
- The playground catalogue confirms these host types, but does not guarantee Docker/Kind/eBPF capabilities. If the Ubuntu playground blocks privileged containers or kernel features, use a full Ubuntu VM instead.
- Extend the playground session before running out of time. Do not keep multiple Kind clusters running unnecessarily.

## 1. Standard Kubernetes — `standard`

**Open:** [Kubernetes multi-node (latest)](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest).

**Exercises:** 03, 06, 08, 09, 10.

Use the existing control-plane terminal. This playground already has Kubernetes and Canal CNI. Do not install Docker or replace the CNI. Missing Docker, Kind, Helm or Cilium in preflight is normal for this profile.

Paste the entire setup block into the playground control-plane terminal:

```bash
(
set -e
# Reuse the existing playground Kubernetes context.
command -v git >/dev/null
command -v python3 >/dev/null
command -v kubectl >/dev/null
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
./lab.sh preflight
./lab.sh env standard --yes
kubectl get nodes -o wide
)
```

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 09 --yes
./lab.sh question 09
./lab.sh check 09 --verbose
```


## 2. Bare Kubernetes — install Cilium yourself — `bare`

**Open:** [Ubuntu 24.04 playground](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node), alternatively a disposable Ubuntu VM.

**Exercises:** 01.

No CNI is installed by the bootstrap. kube-proxy is retained. NotReady nodes are expected before solving lab 01; do not wait for Ready here.

Open a root shell first (run `sudo -i` if you are not root). Paste the entire setup block into the Ubuntu host terminal:

```bash
(
set -e
# On a fresh disposable Ubuntu host only:
command -v git >/dev/null || { apt-get update; apt-get install -y git; }
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env bare --yes
kubectl config current-context
kubectl get nodes -o wide
kubectl -n kube-system get ds
)
```

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 01 --yes
./lab.sh question 01
./lab.sh check 01 --verbose
```


## 3. Cilium — main networking environment — `cilium`

**BPF mount safeguard:** a KodeKloud Ubuntu run created the three Kind nodes successfully but Cilium's `mount-bpf-fs` init container failed with `permission denied`. The bootstrap now checks/mounts BPFFS inside each Kind node before Helm and uses `bpf.autoMount.enabled=false` only after verifying those mounts. If the node itself cannot mount BPFFS, setup stops immediately instead of waiting eight minutes. This is a supported Cilium configuration, not a workaround for provider security restrictions. It has not yet been live-validated in KodeKloud. If blocked, use a full disposable Ubuntu VM or the preconfigured Killercoda Cilium playground (the coursework runner still requires adaptation for non-Kind contexts).

For a fresh session, use the recipe below. To retry a previously failed installation in the same session, `cd ~/ckne-practice-labs`, `git pull --ff-only`, then `./lab.sh env cilium --yes`. The script reuses the named Kind cluster; no need to reinstall Docker or delete it. If BPFFS fails again, do not repeatedly reinstall Cilium.

**Open:** [Ubuntu 24.04 playground](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node), alternatively a disposable Ubuntu VM.

**Exercises:** 02, 04, 07, 11, 14, 16, 17, 18, 20, 22.

This is the main environment for Cilium exercises. The profile installs Cilium with kube-proxy replacement, Gateway API, Hubble Relay, metrics and egress gateway support. Use the same cluster for the group, cleaning up each exercise first. Lab 22 may need the Hubble CLI separately if you use it from the host.

Open a root shell first (run `sudo -i` if you are not root). Paste the entire setup block into the Ubuntu host terminal:

```bash
(
set -e
# On a fresh disposable Ubuntu host only:
command -v git >/dev/null || { apt-get update; apt-get install -y git; }
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env cilium --yes
kubectl config current-context
kubectl get nodes -o wide
kubectl -n kube-system get pods
kubectl get gatewayclass
)
```

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 02 --yes
./lab.sh question 02
./lab.sh check 02 --verbose
```


## 4. Multus — secondary pod networks — `multus`

**Open:** [Ubuntu 24.04 playground](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node), alternatively a disposable Ubuntu VM.

**Exercises:** 05.

The profile installs Cilium and the Multus thick plugin. Bridge and host-local binaries must also be available on the Kind nodes. Check the lab README if a secondary interface fails to appear.

Open a root shell first (run `sudo -i` if you are not root). Paste the entire setup block into the Ubuntu host terminal:

```bash
(
set -e
# On a fresh disposable Ubuntu host only:
command -v git >/dev/null || { apt-get update; apt-get install -y git; }
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env multus --yes
kubectl get nodes
kubectl get crd network-attachment-definitions.k8s.cni.cncf.io
kubectl -n kube-system get pods | grep -i multus
)
```

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 05 --yes
./lab.sh question 05
./lab.sh check 05 --verbose
```


## 5. BGP — Cilium routing — `bgp`

**Open:** [Ubuntu 24.04 playground](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node), alternatively a disposable Ubuntu VM.

**Exercises:** 13.

This prepares the Kubernetes/Cilium side only. An external reachable FRRouting peer with ASN 65002 and worker neighbors using ASN 65001 is still required. The script below does not claim to install that router.

Open a root shell first (run `sudo -i` if you are not root). Paste the entire setup block into the Ubuntu host terminal:

```bash
(
set -e
# On a fresh disposable Ubuntu host only:
command -v git >/dev/null || { apt-get update; apt-get install -y git; }
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env bgp --yes
kubectl get nodes -o wide
kubectl get crd ciliumbgpclusterconfigs.cilium.io
docker network inspect kind
)
```

**Before running the lab:** Provision the external FRR peer using [lab 13](../exercises/13-bgp/README.md) and export its actual IPv4 address as PEER_IP before starting the exercise. Verify router-side BGP routes manually.

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 13 --yes
./lab.sh question 13
./lab.sh check 13 --verbose
```


## 6. ClusterMesh — two Cilium clusters — `multicluster`

**Open:** [Ubuntu 24.04 playground](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node), alternatively a disposable Ubuntu VM.

**Exercises:** 15.

Prefer a full disposable Ubuntu VM with at least 8 vCPU and 16 GB RAM as a starting estimate. Two Kind clusters, each with three nodes, run on one host. Do not open the standard KodeKloud Kubernetes multi-cluster playground: its advertised clusters use older Kubernetes versions and the lab expects named Kind contexts. The bootstrap creates both clusters; connecting them is your exercise.

Open a root shell first (run `sudo -i` if you are not root). Paste the entire setup block into the Ubuntu host terminal:

```bash
(
set -e
# On a fresh disposable Ubuntu host only:
command -v git >/dev/null || { apt-get update; apt-get install -y git; }
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env multicluster --yes
kubectl config get-contexts
kubectl --context kind-ckne-mesh1 get nodes
kubectl --context kind-ckne-mesh2 get nodes
)
```

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 15 --yes
./lab.sh question 15
./lab.sh check 15 --verbose
```


## 7. Istio — service mesh — `istio`

**Open:** [Istio playground](https://kodekloud.com/playgrounds/playground-k8s-with-istio).

**Exercises:** 19, 21.

Use the existing Kubernetes context with Istio in sidecar mode. No Docker/Kind setup needed. Lab 19 uses this baseline; lab 21 additionally needs a tracing-enabled demo and Jaeger/collector. See its individual README before starting.

Paste the entire setup block into the playground control-plane terminal:

```bash
(
set -e
# Reuse the existing playground Kubernetes context.
command -v git >/dev/null
command -v python3 >/dev/null
command -v kubectl >/dev/null
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
./lab.sh preflight
./lab.sh env istio --yes
kubectl get nodes
kubectl -n istio-system get pods
)
```

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 19 --yes
./lab.sh question 19
./lab.sh check 19 --verbose
```


## 8. Inference — Gateway API model routing — `inference`

**Open:** [Ubuntu 24.04 playground](https://kodekloud.com/playgrounds/playground-ubuntu) or [Ubuntu 24.04 multi-node](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node), alternatively a disposable Ubuntu VM.

**Exercises:** 12.

This creates the Cilium baseline, not a complete inference stack. A compatible inference controller, its CRDs, endpoint picker and suitable Gateway are manual prerequisites. Prefer a full disposable VM when additional components need more memory.

Open a root shell first (run `sudo -i` if you are not root). Paste the entire setup block into the Ubuntu host terminal:

```bash
(
set -e
# On a fresh disposable Ubuntu host only:
command -v git >/dev/null || { apt-get update; apt-get install -y git; }
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi
cd "$REPO"
bash environments/install-ubuntu.sh
./lab.sh preflight
docker info
./lab.sh env inference --yes
kubectl get nodes
kubectl get gatewayclass
kubectl get crd | grep -i gateway
)
```

**Before running the lab:** Install a compatible controller and endpoint picker following [lab 12](../exercises/12-inference/README.md) and the upstream inference guide. The setup script checks for the inference CRD; do not start the exercise until the required components are available.

Once setup and any manual prerequisites are complete, start the first exercise:
```bash
cd "$HOME/ckne-practice-labs"
./lab.sh setup 12 --yes
./lab.sh question 12
./lab.sh check 12 --verbose
```


## Switch exercises, check and clean up

Once an environment is ready, you do not need to run the full installation block for every exercise in that profile. Clean up the previous exercise first, then set up the next one. Example for standard labs:


```bash
cd "$HOME/ckne-practice-labs"
./lab.sh cleanup 09 --yes
./lab.sh setup 06 --yes
./lab.sh question 06
./lab.sh check 06 --verbose
```

Before switching profiles, check `kubectl config current-context`. For cluster-wide labs, never run two at once. Use `./lab.sh reset NN --yes` for an existing exercise namespace if you want to restart it. On a fresh playground, repeat the profile's full setup block. Do not re-run setup while an exercise is in progress.

When finished with your dedicated Kind host, delete only the named lab cluster that you own, e.g.:


```bash
kind get clusters
# Example: remove only the Cilium practice cluster after finishing:
kind delete cluster --name ckne-cilium
```

For ClusterMesh, delete `ckne-mesh1` and `ckne-mesh2` separately when no longer needed. For an equivalent custom sandbox, `CKNE_ALLOW_CUSTOM_CONTEXT=1` is supported after verifying the context; some labs have hard-coded Kind context names and require the supplied profile.

## Validation limits and references

The scripts and version pins are development recipes, not a live-certified compatibility matrix. KodeKloud's catalogue was checked; actual playground permissions and installed versions must still be validated. Lab 12 (inference), lab 13 (BGP) and lab 21 (tracing) require extra manual infrastructure. Multus plugins and advanced kernel features also require live verification. A successful base bootstrap does not prove those labs are fully operational.

- Cilium Kind: https://docs.cilium.io/en/stable/installation/kind/
- Cilium CLI: https://docs.cilium.io/en/stable/gettingstarted/k8s-install-default/
- ClusterMesh: https://docs.cilium.io/en/stable/network/clustermesh/setup/
- Egress gateway: https://docs.cilium.io/en/stable/network/egress-gateway/
- BGP: https://docs.cilium.io/en/stable/network/bgp-control-plane/
- Inference: https://gateway-api-inference-extension.sigs.k8s.io/guides/
- Istio tracing: https://istio.io/latest/docs/tasks/observability/distributed-tracing/
- [KodeKloud playground catalogue](https://kodekloud.com/playgrounds)
- [KodeKloud Kubernetes multi-cluster specifications](https://kodekloud.com/playgrounds/playground-kubernetes-multi-cluster)
