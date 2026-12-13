# Gateway API gRPC routing

## Playground and prerequisites
Cilium Gateway API playground or Envoy Gateway playground with Gateway API CRDs, accepted GatewayClass and GRPCRoute support. Open https://killercoda.com/course/ckne and choose a suitable fresh environment; the precise playground name and installed versions have not been verified. Run `kubectl get nodes`, `helm list -A` and `cilium version` (where applicable). Use a fresh cluster per lab, particularly for CNI changes. Keep the existing chart version and use --reuse-values for Cilium upgrades. Inspect available values and CRDs first.

## Setup — paste into terminal

```bash
kubectl create ns gap-grpc
kubectl -n gap-grpc create deployment grpc --image=ghcr.io/grpc-ecosystem/grpc-health-probe:v0.4.38 --dry-run=client -o yaml > /tmp/gap-grpc-client-example.yaml
kubectl -n gap-grpc create deployment echo --image=traefik/whoami
kubectl -n gap-grpc expose deploy echo --port=80
kubectl get gatewayclass
kubectl api-resources | grep -i grpc
```

## Exam task (20–30 minutes)
Configuration-only lab: create Gateway named grpc-gw in gap-grpc using an accepted GatewayClass, HTTP listener port 80. Create GRPCRoute grpc-route attaching to grpc-gw, hostname grpc.example.test, matching service demo.Echo and method SayHello, backendRef echo port 80. Verify Accepted and ResolvedRefs. The whoami backend is HTTP, not gRPC: do not claim functional gRPC. Optional extension: replace it with a real gRPC echo server and test using grpcurl.

## Verification
Run commands individually; replace placeholders. For negative connectivity tests a timeout/denial is expected. Score 2 points each: prerequisites, resource configuration, correct selection, functional verification (or explicit configuration-only limitation), and independent completion within time. Record actual results; this is manual grading, not an automated checker.

```bash
kubectl -n gap-grpc get gateway,grpcroute -o yaml
kubectl -n gap-grpc describe grpcroute grpc-route
```

## Reset
```bash
kubectl delete ns gap-grpc
```
Reset the playground for complete rollback of cluster-wide changes. These labs are authored but not executed or validated on a live cluster.
