# Lab 13: Advertise a LoadBalancer IP using BGP

Environment: `bgp` | Tutorial, not timed.

Configure Cilium BGP v2 resources to peer worker nodes (ASN 65001) with a router (ASN 65002). Advertise the web LoadBalancer IP from 172.31.99.0/24. Record established sessions and confirm advertised routes at the peer.

## Completion checklist
- LoadBalancer IP allocated
- BGP cluster and peer configuration exists
- BGP session established
- Service advertised

Run `./lab.sh check 13` from the repository root.
ADVANCED / MANUAL PREREQUISITE: provision an FRRouting peer reachable on the Kind network, with ASN 65002 and neighbor statements for worker node IPs (remote-as 65001). Export PEER_IP. Verify `show bgp ipv4 unicast` on the router manually; checker covers Cilium-side advertisements only. See https://docs.cilium.io/en/stable/network/bgp-control-plane/.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `bgp`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Manual prerequisite: provision a reachable FRRouting router on the Kind network with ASN 65002 and worker neighbors using remote ASN 65001. Install/configure it separately, determine its actual IP and export PEER_IP before running setup. No automated router provisioner is supplied.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env bgp --yes
# STOP: provision the external FRR peer and export PEER_IP before setup.
./lab.sh setup 13 --yes
./lab.sh question 13
./lab.sh check 13
./lab.sh shell 13
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
docker network inspect kind
kubectl get nodes -o wide --show-labels
kubectl api-resources | grep -i bgp
kubectl -n kube-system exec ds/cilium -- cilium-dbg bgp peers
k get svc web -o wide
```

Check peer reachability, TCP 179, ASN and node selectors. On the FRR router, use vtysh and inspect show bgp summary and show bgp ipv4 unicast. See the [Cilium BGP guide](https://docs.cilium.io/en/stable/network/bgp-control-plane/). Verify router-side routes manually in addition to checker results.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 13 --verbose
./lab.sh hint 13
# Only if stuck, reveal the reference answer:
./lab.sh solution 13
# After completion, on the same disposable context:
./lab.sh cleanup 13 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 13 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
