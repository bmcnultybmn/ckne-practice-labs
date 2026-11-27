# Lab 05 — Add a secondary network interface

**Environment:** `multus` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The Multus profile supplies Cilium and the Multus thick plugin. Setup creates ckne-05 only; you create the attachment and pod.

From the repository root, with host tools installed:

```bash
./lab.sh env multus --yes
```


```bash
./lab.sh setup 05 --yes
kubectl config current-context
./lab.sh shell 05
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-05`. Use normal `kubectl -n ckne-05` outside that shell.

## 2. Your task

Give one pod a second network interface using a separate subnet.

1. Create a NetworkAttachmentDefinition named extra-net in ckne-05.
2. Use the bridge CNI plugin with bridge name cknebr0 and host-local IPAM subnet 192.168.77.0/24.
3. Create a pod named dual with the extra-net attachment. Use an image with iproute2, such as nicolaka/netshoot:v0.13, and keep it running.
4. Inspect net1 inside dual and confirm its IPv4 address is in the specified subnet.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get crd network-attachment-definitions.k8s.cni.cncf.io
kubectl -n kube-system get pods | grep -i multus
k get network-attachment-definitions
k get pods -o wide
# After creating the pod:
k describe pod dual
k exec dual -- ip addr
```

## 4. Check your progress

The automated checker evaluates:
- NetworkAttachmentDefinition extra-net exists
- Pod dual has net1
- net1 has an address in the requested subnet

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 05 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 05
./lab.sh solution 05
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 05 --yes
# To restart instead:
# ./lab.sh reset 05 --yes
```

## Limitations and manual verification

Bridge and host-local plugin binaries must be present on the Kind nodes. Multus compatibility is untested. The checker does not independently inspect the bridge/IPAM config or prove secondary-network connectivity.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
