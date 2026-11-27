# Lab 21: Find a slow hop with distributed tracing

Environment: `istio` | Tutorial, not timed.

Generate requests to an instrumented multi-service demo with a known slow hop; locate a trace in Jaeger, export its JSON into trace.json, and identify the slow service in answer.env.

## Completion checklist
- Trace has multiple spans
- Trace covers multiple services
- Slow service matches longest span

Run `./lab.sh check 21` from the repository root.
ADVANCED / MANUAL PREREQUISITE: this exercise needs a tracing-enabled Istio environment with Jaeger and a multi-service demo. Follow https://istio.io/latest/docs/tasks/observability/distributed-tracing/ and inject a delay in a downstream hop. The longest-span check is a learning proxy and not proof of root cause. No automatic telemetry stack setup is provided.
