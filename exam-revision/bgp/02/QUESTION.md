# BGP 02 — Restrict incorrect LoadBalancer advertisements

**Exam-style | Target: 12–15 min** (original practice, not real exam material).

## Setup — before starting the timer

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium BGP**. Start a fresh disposable playground and wait until ready. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-bgp/02" && cd "$HOME/ckne-bgp/02" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/bgp/lab.py' -o lab.py && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/bgp/02/QUESTION.md' -o QUESTION.md && python3 lab.py setup 02 --yes
```

Wait for READY. Setup uses a dedicated FRR container on the controlplane, exposed on its Docker IP and TCP 179 in a single-node playground (or controlplane TCP 1179 in a two-node playground), to avoid interfering with the playground's own external router. It checks BGP is already enabled and refuses existing ClusterConfigs. It creates two LoadBalancer Services. Actual node name, hostname, peer IP, TCP port, ASNs and selected node Pod CIDR are in `environment.json`. On the single-node playground, the selected node is `controlplane`. If BLOCKED, don't start the timer; read the error. A new playground is needed for each question.

## Task

The BGP session is already established on the selected node and the external router receives the wrong VIP.

1. Inspect the BGP peers, advertised routes and existing Cilium BGP resources. Identify why the private service is being advertised instead of the public one.
2. Correct the existing configuration so that **only** the public LoadBalancer IP (198.18.42.10) is advertised. The private VIP (198.18.42.11) must be withdrawn. Do not advertise ClusterIPs or Pod CIDRs.
3. Preserve the existing peer address, ASNs, TCP port, node scope and both Services. Do not recreate the router or change the Services.
4. Verify the peer remains Established and that FRR receives exactly **198.18.42.10/32**.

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
python3 lab.py routes 02
python3 lab.py check 02
```

The checker inspects session state, exact prefixes in FRR's BGP RIB and node scope. It does not test external HTTP connectivity or predict an exam score. [Solution (after attempting)](solution.md).
