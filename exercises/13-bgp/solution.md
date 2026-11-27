# Reference solution

From the lab directory, with the lab environment selected:

```bash
test -n "${PEER_IP:-}" || { echo 'Export PEER_IP with the external router IPv4 address'; exit 2; }
sed "s/PEER_IP/$PEER_IP/g" bgp.yaml | kubectl apply -f -
k label svc web advertise=ckne --overwrite
```

Run the checker again after resources converge.
ADVANCED / MANUAL PREREQUISITE: provision an FRRouting peer reachable on the Kind network, with ASN 65002 and neighbor statements for worker node IPs (remote-as 65001). Export PEER_IP. Verify `show bgp ipv4 unicast` on the router manually; checker covers Cilium-side advertisements only. See https://docs.cilium.io/en/stable/network/bgp-control-plane/.
