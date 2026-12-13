# Cilium L7 HTTP policy

## Playground and prerequisites
Cilium playground with L7 proxy enabled. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-l7
kubectl -n gap-l7 create deployment web --image=nginx:alpine
kubectl -n gap-l7 expose deploy web --port=80
kubectl -n gap-l7 run allowed --image=curlimages/curl --labels=role=allowed --restart=Never --command -- sleep 3600
kubectl -n gap-l7 run denied --image=curlimages/curl --labels=role=denied --restart=Never --command -- sleep 3600
kubectl -n gap-l7 wait --for=condition=Ready pod --all --timeout=120s
```

## Exam task (20–30 minutes)
Create CiliumNetworkPolicy named web-http selecting app=web. Allow ingress only from role=allowed on TCP 80, HTTP GET path / exactly. Deny POST /, GET /private, and requests from role=denied. Do not modify the Service.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n gap-l7 exec allowed -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://web/
kubectl -n gap-l7 exec allowed -- curl -sS -m 5 -X POST -o /dev/null -w '%{http_code}\n' http://web/
kubectl -n gap-l7 exec allowed -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://web/private
kubectl -n gap-l7 exec denied -- curl -sS -m 5 http://web/
```

## Reset
```bash
kubectl delete ns gap-l7
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
