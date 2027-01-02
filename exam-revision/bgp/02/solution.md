# Solution

Read only after attempting. Use the addresses in `environment.json`; substitute the printed real selected node hostname and peer IP and TCP port below. Apply these resources with `kubectl apply -f bgp.yaml`.

The existing advertisement selects `exposure: private`. Change it to `public` (leave the session intact).

```yaml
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
```

Verify with `python3 lab.py check 02`.
