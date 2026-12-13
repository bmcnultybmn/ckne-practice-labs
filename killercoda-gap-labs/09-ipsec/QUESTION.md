# IPsec transparent encryption

## Playground and prerequisites
Fresh Cilium playground, preferably two nodes; do not combine with WireGuard. Kernel XFRM support required. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-ipsec
kubectl -n gap-ipsec create deployment web --image=nginx:alpine --replicas=2
kubectl -n gap-ipsec expose deploy web --port=80
kubectl -n gap-ipsec rollout status deploy/web
helm -n kube-system get values cilium -a
kubectl get nodes -o wide
```

## Exam task (20–30 minutes)
Using the documentation matching installed Cilium version, create cilium-ipsec-keys Secret in kube-system with a valid freshly generated lab key, then enable encryption.enabled=true and encryption.type=ipsec retaining Helm values. Verify agent health, encryption status and service connectivity. On two nodes verify XFRM state/traffic; single node cannot prove cross-node encryption. Never commit generated keys.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n kube-system rollout status ds/cilium
kubectl -n kube-system exec ds/cilium -- cilium-dbg encrypt status
ip xfrm state
kubectl -n gap-ipsec run probe --image=curlimages/curl --restart=Never --rm -i -- curl -fsS http://web
```

## Reset
```bash
kubectl delete ns gap-ipsec
# Reset playground before removing encryption keys.
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
