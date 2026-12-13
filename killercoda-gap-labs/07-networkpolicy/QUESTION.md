# Combined namespace and pod selectors

## Playground and prerequisites
Any Kubernetes playground with enforcing CNI (Cilium recommended). Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-server
kubectl create ns gap-client
kubectl create ns gap-other
kubectl -n gap-server create deployment web --image=nginx:alpine
kubectl -n gap-server expose deploy web --port=80
kubectl -n gap-client run good --image=curlimages/curl --labels=role=trusted --restart=Never --command -- sleep 3600
kubectl -n gap-client run bad --image=curlimages/curl --labels=role=other --restart=Never --command -- sleep 3600
kubectl -n gap-other run wrongns --image=curlimages/curl --labels=role=trusted --restart=Never --command -- sleep 3600
kubectl -n gap-server rollout status deploy/web
kubectl -n gap-client wait --for=condition=Ready pod --all --timeout=120s
kubectl -n gap-other wait --for=condition=Ready pod --all --timeout=120s
```

## Exam task (20–30 minutes)
Create networking.k8s.io/v1 NetworkPolicy allow-trusted in gap-server selecting app=web. Allow TCP 80 only from role=trusted pods in gap-client namespace. Put namespaceSelector and podSelector in the SAME from item (AND). All other ingress to selected pods must be denied. Do not add egress restrictions.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n gap-client exec good -- curl -fsS -m 5 http://web.gap-server.svc.cluster.local
kubectl -n gap-client exec bad -- curl -fsS -m 5 http://web.gap-server.svc.cluster.local
kubectl -n gap-other exec wrongns -- curl -fsS -m 5 http://web.gap-server.svc.cluster.local
```

## Reset
```bash
kubectl delete ns gap-server gap-client gap-other
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
