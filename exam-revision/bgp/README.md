# Cilium BGP — three exam-style labs

Start with a fresh [KillerCoda CKNE](https://killercoda.com/course/ckne) **Playground Cilium BGP** for every exercise. Each question page includes the one-command setup and links to relevant documentation.

| Lab | Topic | Target |
|---|---|---|
| [01](01/QUESTION.md) | Build an eBGP session and advertise one LoadBalancer | 15–20 min |
| [02](02/QUESTION.md) | Restrict incorrect LoadBalancer advertisements | 12–15 min |
| [03](03/QUESTION.md) | Repair peering and advertise Pod CIDR plus public VIP | 20 min |

The setup runs its own FRR container, with an isolated routing table, and uses TCP 179 in a single-node playground (TCP 1179 in a two-node playground). The selected node initiates a multi-hop eBGP session. The router's RIB is checked, not external HTTP traffic. Use a fresh cluster per lab. These are original exam-style exercises, not real questions; setup is syntax-checked but not yet tested on live KillerCoda.
