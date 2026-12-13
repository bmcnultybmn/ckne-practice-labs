# WireGuard transparent encryption

## Playground and prerequisites
Cilium playground, preferably two nodes for tunnel verification; kernel must support WireGuard. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-wg
kubectl -n gap-wg create deployment web --image=nginx:alpine --replicas=2
kubectl -n gap-wg expose deploy web --port=80
kubectl -n gap-wg rollout status deploy/web
helm -n kube-system get values cilium -a
kubectl get nodes -o wide
```

## Exam task (20–30 minutes)
Enable encryption.enabled=true and encryption.type=wireguard using Helm, retaining existing values and chart version. Ensure agents roll out successfully. Verify encryption status and connectivity. On two nodes demonstrate a peer and cross-node traffic; on one node only configuration/interface verification is possible.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n kube-system rollout status ds/cilium
kubectl -n kube-system exec ds/cilium -- cilium-dbg status --verbose
kubectl -n gap-wg run probe --image=curlimages/curl --restart=Never --rm -i -- curl -fsS http://web
```

## Reset
```bash
kubectl delete ns gap-wg
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
