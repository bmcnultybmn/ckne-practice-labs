# Per-Service Maglev

## Playground and prerequisites
Cilium playground with kube-proxy replacement enabled. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-maglev
kubectl -n gap-maglev create deployment web --image=nginx:alpine --replicas=2
kubectl -n gap-maglev expose deploy web --name=payments --type=NodePort --port=80
kubectl -n gap-maglev expose deploy web --name=catalog --type=NodePort --port=80
kubectl -n gap-maglev rollout status deploy/web
helm -n kube-system get values cilium -a
```

## Exam task (20–30 minutes)
Keep global loadBalancer.algorithm=random; enable loadBalancer.algorithmAnnotation=true, preserving other Helm values. Recreate payments Service if required with service.cilium.io/lb-algorithm: maglev (annotation at creation). Leave catalog on default algorithm. Verify service connectivity and Maglev table evidence for payments.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n gap-maglev get svc -o yaml
kubectl -n kube-system exec ds/cilium -- cilium-dbg service list
kubectl -n kube-system exec ds/cilium -- cilium-dbg bpf lb maglev list
```

## Reset
```bash
kubectl delete ns gap-maglev
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
