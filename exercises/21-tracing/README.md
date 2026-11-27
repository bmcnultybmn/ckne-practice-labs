# Lab 21: Find a slow hop with distributed tracing

Environment: `istio` | Tutorial, not timed.

Generate requests to an instrumented multi-service demo with a known slow hop; locate a trace in Jaeger, export its JSON into trace.json, and identify the slow service in answer.env.

## Completion checklist
- Trace has multiple spans
- Trace covers multiple services
- Slow service matches longest span

Run `./lab.sh check 21` from the repository root.
ADVANCED / MANUAL PREREQUISITE: this exercise needs a tracing-enabled Istio environment with Jaeger and a multi-service demo. Follow https://istio.io/latest/docs/tasks/observability/distributed-tracing/ and inject a delay in a downstream hop. The longest-span check is a learning proxy and not proof of root cause. No automatic telemetry stack setup is provided.

## Setup and practice workflow

**Playground:** [Istio playground](https://kodekloud.com/playgrounds/playground-k8s-with-istio). Profile: `istio`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Manual prerequisite: a compatible tracing collector/Jaeger, instrumented multi-service demo and a deliberately slow downstream hop. Setup creates only the lab namespace; it does not deploy the telemetry stack.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env istio --yes
# Install the tracing demo and collector as described above; setup alone is insufficient.
./lab.sh setup 21 --yes
./lab.sh question 21
./lab.sh check 21
./lab.sh shell 21
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get pods,svc -A | grep -Ei 'jaeger|otel|tracing|productpage|reviews'
k get pods,svc
kubectl -n istio-system get pods
# Inspect the demo namespace and its gateway before sending requests.
```

Follow the [Istio tracing documentation](https://istio.io/latest/docs/tasks/observability/distributed-tracing/) for your installed version. Generate traffic, inspect the Jaeger trace timeline, export the actual JSON to trace.json and record the service in answer.env using the key in lab.json. Distinguish inclusive span duration from downstream latency.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 21 --verbose
./lab.sh hint 21
# Only if stuck, reveal the reference answer:
./lab.sh solution 21
# After completion, on the same disposable context:
./lab.sh cleanup 21 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 21 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
