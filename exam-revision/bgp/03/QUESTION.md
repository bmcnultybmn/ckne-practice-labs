# BGP 03 — Repair peering and advertise Pod CIDR plus public VIP

**Exam-style | Target: 20 min** (original practice, not real exam material).

## Setup — before starting the timer

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium BGP**. Start a fresh disposable playground and wait until ready. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-bgp/03" && cd "$HOME/ckne-bgp/03" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/bgp/lab.py' -o lab.py && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/bgp/03/QUESTION.md' -o QUESTION.md && python3 lab.py setup 03 --yes
```

Wait for READY. Setup uses a dedicated FRR container on the controlplane, exposed on its Docker IP and TCP 179 in a single-node playground (or controlplane TCP 1179 in a two-node playground), to avoid interfering with the playground's own external router. It checks BGP is already enabled and refuses existing ClusterConfigs. It creates two LoadBalancer Services. Actual node name, hostname, peer IP, TCP port, ASNs and selected node Pod CIDR are in `environment.json`. On the single-node playground, the selected node is `controlplane`. If BLOCKED, don't start the timer; read the error. A new playground is needed for each question.

## Task

A BGP configuration was applied, but the external router isn't learning the required routes.

1. Troubleshoot and repair the existing peering using the Cilium resources, peer status and agent logs. The router is AS **65000** and the selected node is AS **65001**. Keep the peer address, TCP port from `environment.json`, and multihop TTL **3**.
2. Configure advertisements so that the router learns **both** the selected node's IPv4 Pod CIDR (see `environment.json`) and public Service LoadBalancer IP **198.18.42.10/32**.
3. The private LoadBalancer IP **198.18.42.11/32**, ClusterIPs and any other node's Pod CIDR must not be advertised. Only the selected node should participate in BGP.
4. Verify the BGP session is Established and the router has exactly the two requested prefixes. Do not change the router, workloads or Service IPs.

## Documentation

- [Cilium BGP Control Plane resources](https://docs.cilium.io/en/stable/network/bgp-control-plane/bgp-control-plane-configuration/)
- [BGP troubleshooting](https://docs.cilium.io/en/stable/network/bgp-control-plane/bgp-control-plane-troubleshooting/)
- [BGP operation and status](https://docs.cilium.io/en/stable/network/bgp-control-plane/bgp-control-plane-operation/)
- [LoadBalancer IPAM](https://docs.cilium.io/en/stable/network/lb-ipam/)

These are public vendor references for exam-style practice, not a guarantee of allowed exam resources.

## Verification

```bash
cilium bgp peers
cilium bgp routes advertised ipv4 unicast
python3 lab.py routes 03
python3 lab.py check 03
```

The checker inspects session state, exact prefixes in FRR's BGP RIB and node scope. It does not test external HTTP connectivity or predict an exam score. [Solution (after attempting)](solution.md).
