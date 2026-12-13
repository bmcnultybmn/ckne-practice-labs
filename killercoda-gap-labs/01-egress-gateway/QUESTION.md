# Egress Gateway

## Playground and prerequisites
Cilium playground with two nodes preferred; external test destination reachable from nodes. Single node is sufficient for policy selection. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-egress
kubectl -n gap-egress create deployment client --image=curlimages/curl -- sleep 3600
kubectl -n gap-egress label deployment client app=client --overwrite
kubectl -n gap-egress rollout status deploy/client
kubectl get nodes -o wide
ip -4 addr
helm -n kube-system get values cilium -a
```

## Exam task (20–30 minutes)
Enable egressGateway.enabled, bpf.masquerade and kubeProxyReplacement using existing chart version and retained values. Restart Cilium if required. Label one node gap-egress=true. Create CiliumEgressGatewayPolicy named gap-egress selecting pods app=client in gap-egress, destinationCIDRs containing a reachable external IPv4 /32, nodeSelector matching that node, and an interface or egressIP actually present on it. Do not select unrelated pods. Record destination and observed source IP using a controlled external receiver or packet capture on the egress node.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl get ciliumegressgatewaypolicy gap-egress -o yaml
kubectl -n kube-system exec ds/cilium -- cilium-dbg bpf egress list
kubectl -n gap-egress exec deploy/client -- curl -m 5 http://DESTINATION
```

## Reset
```bash
kubectl delete ciliumegressgatewaypolicy gap-egress
kubectl delete ns gap-egress
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
