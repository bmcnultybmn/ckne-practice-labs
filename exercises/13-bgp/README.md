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
