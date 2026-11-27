# Reference solution

From the lab directory, with the lab environment selected:

```bash
echo 'Open the Jaeger UI or query /api/traces after generating requests. Export one full trace JSON to trace.json.'
echo 'Set SLOW_SERVICE to the service with the longest relevant span in answer.env.'
```

Run the checker again after resources converge.
ADVANCED / MANUAL PREREQUISITE: this exercise needs a tracing-enabled Istio environment with Jaeger and a multi-service demo. Follow https://istio.io/latest/docs/tasks/observability/distributed-tracing/ and inject a delay in a downstream hop. The longest-span check is a learning proxy and not proof of root cause. No automatic telemetry stack setup is provided.
