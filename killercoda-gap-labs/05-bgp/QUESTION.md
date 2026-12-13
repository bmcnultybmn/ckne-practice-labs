# Cilium BGP control plane

## Playground and prerequisites
Cilium playground with BGP v2 CRDs, node access and optional FRR peer; without peer only resource/configuration verification. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-bgp
kubectl -n gap-bgp create deployment web --image=nginx:alpine
kubectl -n gap-bgp expose deploy web --type=LoadBalancer --port=80
kubectl get nodes -o wide
kubectl api-resources | grep -i bgp
helm -n kube-system get values cilium -a
```

## Exam task (20–30 minutes)
Enable bgpControlPlane.enabled. Create CiliumBGPClusterConfig selecting a labelled node, local ASN 65001 and peer ASN 65002 at an actual reachable lab peer IP (or a documented placeholder for configuration-only mode). Create CiliumBGPPeerConfig and CiliumBGPAdvertisement advertising LoadBalancerIP for selected Services. Create a nonoverlapping CiliumLoadBalancerIPPool for the web Service if required. Verify peer and advertised routes if a peer is present. Do not claim Established without a peer.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl get ciliumbgpclusterconfig,ciliumbgppeerconfig,ciliumbgpadvertisement -o yaml
kubectl -n gap-bgp get svc
cilium bgp peers
cilium bgp routes advertised ipv4 unicast
```

## Reset
```bash
kubectl delete ns gap-bgp
# Delete only BGP resources and IP pool you created.
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
