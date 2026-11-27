# Lab 01 — Install Cilium on a bare Kubernetes cluster

**Environment:** bare | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open a disposable [KodeKloud Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a dedicated Ubuntu VM. Use the [complete bare-environment setup block](../../environments/README.md#2-bare-kubernetes--install-cilium-yourself--bare) to install the tools and create the cluster. Do not use the standard Kubernetes playground.

From the repository root, after installing the host tools:

```bash
./lab.sh env bare --yes
./lab.sh setup 01 --yes
kubectl config current-context
kubectl get nodes
kubectl -n ckne-01 get pods
```

**Starting state:** context `kind-ckne-bare`, one control plane and two workers, no default CNI, existing kube-proxy DaemonSet, and an nginx Deployment named `web` in namespace `ckne-01`. Nodes may be NotReady and the web pod may be Pending: this is intentional. You are not being asked to create the cluster or deployment.

If Cilium is already installed from an earlier attempt, reset the lab on this dedicated cluster before beginning.

## 2. Your task

The Kubernetes cluster is running, but its pods cannot become operational because no CNI has been installed. Install Cilium using Helm and restore normal pod networking.

Complete these requirements:

- Use the official Cilium Helm chart, release name `cilium`, in namespace `kube-system`.
- Use the chart version pinned in `environments/versions.env` (currently 1.20.0).
- Configure IPAM mode to `kubernetes`, using the existing Kubernetes pod CIDRs.
- Retain the existing kube-proxy DaemonSet. Disable Cilium kube-proxy replacement for this exercise.
- Configure one Cilium operator replica.
- Bring the Cilium agents and all three Kubernetes nodes to Ready.
- Ensure the existing `web` Deployment in namespace `ckne-01` becomes Available without changing its workload specification.

Do not install a second CNI, remove kube-proxy, recreate the deployment or change the cluster context to make the checks pass.

## 3. Useful inspection commands

These help you inspect the starting state or troubleshoot; they do not install Cilium.

```bash
kubectl get nodes -o wide
kubectl -n kube-system get ds,pods -o wide
helm list -n kube-system
kubectl -n ckne-01 describe deployment web
kubectl get events -A --sort-by=.lastTimestamp | tail -15
```

Use the [Cilium Kind installation documentation](https://docs.cilium.io/en/stable/installation/kind/) and Helm chart values to find the settings. Remember the concepts: **chart → IPAM → kube-proxy choice → readiness**.

## 4. Check your progress

Run from the repository root as often as you like:

```bash
./lab.sh check 01 --verbose
```

Or from this exercise directory:

```bash
./check.sh --verbose
```

The checker verifies the Helm release version, Kubernetes IPAM, kube-proxy replacement disabled, kube-proxy ready, one operator replica, Cilium agents ready, nodes Ready and web deployment Available. Initially some checks should show TODO. Allow time for pods to converge after installation.

## 5. If stuck

```bash
./lab.sh hint 01
./lab.sh solution 01
```

The reference solution uses short, sequential commands. You do not need to memorize a large automation script.

## 6. Finish or repeat

```bash
./lab.sh cleanup 01 --yes
# To repeat instead:
# ./lab.sh reset 01 --yes
```

Cleanup removes the exercise namespace and Cilium from the dedicated bare cluster; NotReady nodes afterwards are expected. The next Cilium exercises use the separate `cilium` profile, not this bare cluster.

**Validation:** the environment and checker are development recipes and have not been tested live on KodeKloud. The checker verifies the listed configuration and availability, not end-to-end network performance or unchanged workload identity.
