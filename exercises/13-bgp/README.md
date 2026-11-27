# Lab 13 — Advertise a LoadBalancer IP using BGP

**Environment:** `bgp` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The bgp profile enables the Cilium BGP control plane. Setup creates web and its LoadBalancer Service. An external FRRouting peer on the Kind network must be provisioned separately.

From the repository root, with host tools installed:

```bash
./lab.sh env bgp --yes
```

Provision the external BGP peer before configuring BGP; see the limitations below.


```bash
./lab.sh setup 13 --yes
kubectl config current-context
./lab.sh shell 13
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-13`. Use normal `kubectl -n ckne-13` outside that shell.

## 2. Your task

Allocate a LoadBalancer address and advertise it to the external router.

1. Configure the external router ASN 65002 with worker neighbors using remote ASN 65001. Determine its reachable IPv4 address.
2. Create CiliumLoadBalancerIPPool ckne-pool with CIDR 172.31.99.0/24 and Service selector advertise=ckne. Label Service web accordingly.
3. Create CiliumBGPClusterConfig ckne-bgp selecting workers (local ASN 65001), CiliumBGPPeerConfig ckne-peer for the IPv4 unicast family, and CiliumBGPAdvertisement ckne-ad advertising the selected Service LoadBalancer IP. Use the external router's actual peer IP.
4. Confirm BGP sessions are Established and the allocated IP is advertised. Verify the corresponding route on the external router.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
docker network inspect kind
kubectl get nodes -o wide --show-labels
kubectl api-resources | grep -i bgp
kubectl -n kube-system exec ds/cilium -- cilium-dbg bgp peers
k get svc web -o wide
```

## 4. Check your progress

The automated checker evaluates:
- LoadBalancer IP in requested range
- BGP cluster and peer configuration exist
- At least one BGP session established
- Cilium advertises Service IP

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 13 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 13
./lab.sh solution 13
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 13 --yes
# To restart instead:
# ./lab.sh reset 13 --yes
```

## Limitations and manual verification

MANUAL PREREQUISITE: provision FRR and export PEER_IP for the automated solution. See https://docs.cilium.io/en/stable/network/bgp-control-plane/. In FRR vtysh inspect show bgp summary and show bgp ipv4 unicast. Checker does not verify every peer or the router's installed route.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
