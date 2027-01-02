# BGP 01 — Build an eBGP session and advertise one LoadBalancer

**Exam-style | Target: 15–20 min** (original practice, not real exam material).

## Setup — before starting the timer

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium BGP**. Start a fresh disposable playground and wait until ready. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-bgp/01" && cd "$HOME/ckne-bgp/01" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/bgp/lab.py' -o lab.py && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/bgp/01/QUESTION.md' -o QUESTION.md && python3 lab.py setup 01 --yes
```

Wait for READY. Setup uses a dedicated FRR container on the controlplane, exposed on its Docker IP and TCP 179 in a single-node playground (or controlplane TCP 1179 in a two-node playground), to avoid interfering with the playground's own external router. It checks BGP is already enabled and refuses existing ClusterConfigs. It creates two LoadBalancer Services. Actual node name, hostname, peer IP, TCP port, ASNs and selected node Pod CIDR are in `environment.json`. On the single-node playground, the selected node is `controlplane`. If BLOCKED, don't start the timer; read the error. A new playground is needed for each question.

## Task

The lab provides an external FRR router (AS 65000) and two LoadBalancer Services. No Cilium BGP resources have been created for you.

1. Establish an IPv4 unicast eBGP session **only on the selected node** using local AS **65001** and remote AS **65000**. Use the actual peer IP and selected node hostname in `environment.json`. The router listens on TCP port **routerPort** from `environment.json`, and the lab requires eBGP multihop TTL **3**.
2. Create the required Cilium BGP resources named `ckne-bgp-router` (ClusterConfig), `ckne-bgp-peer` (PeerConfig), and `ckne-bgp-adv` (Advertisement). Select the advertisement with label `advertise: ckne-bgp`.
3. Advertise only the LoadBalancer IP of Service `public` in namespace `ckne-bgp` (label `exposure: public`). Do not advertise the private VIP, ClusterIPs or Pod CIDRs.
4. Verify the session is Established and the router learned exactly **198.18.42.10/32**.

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
python3 lab.py routes 01
python3 lab.py check 01
```

The checker inspects session state, exact prefixes in FRR's BGP RIB and node scope. It does not test external HTTP connectivity or predict an exam score. [Solution (after attempting)](solution.md).
