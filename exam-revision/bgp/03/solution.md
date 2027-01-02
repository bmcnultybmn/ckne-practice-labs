# Solution

Read only after attempting. Use the addresses in `environment.json`; substitute the printed real selected node hostname and peer IP and TCP port below. Apply these resources with `kubectl apply -f bgp.yaml`.

Check the Cilium agent logs for `bgp-control-plane` and compare the remote ASN. Correct the ClusterConfig peerASN to `65000`. The existing advertisement selects both Services, and is missing PodCIDR. Apply:

```yaml
apiVersion: cilium.io/v2
kind: CiliumBGPClusterConfig
metadata:
  name: ckne-bgp-router
spec:
  nodeSelector:
    matchLabels:
      kubernetes.io/hostname: NODE_HOSTNAME
  bgpInstances:
  - name: edge
    localASN: 65001
    peers:
    - name: frr
      peerASN: 65000
      peerAddress: ROUTER_IP
      peerConfigRef:
        name: ckne-bgp-peer
---
apiVersion: cilium.io/v2
kind: CiliumBGPPeerConfig
metadata:
  name: ckne-bgp-peer
spec:
  transport:
    peerPort: ROUTER_PORT
  ebgpMultihop: 3
  families:
  - afi: ipv4
    safi: unicast
    advertisements:
      matchLabels:
        advertise: ckne-bgp
---
apiVersion: cilium.io/v2
kind: CiliumBGPAdvertisement
metadata:
  name: ckne-bgp-adv
  labels:
    advertise: ckne-bgp
spec:
  advertisements:
  - advertisementType: Service
    service:
      addresses:
      - LoadBalancerIP
    selector:
      matchLabels:
        lab: ckne-bgp
        exposure: public
  - advertisementType: PodCIDR
```

Verify with `python3 lab.py check 03`.
