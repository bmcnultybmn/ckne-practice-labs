# Lab 21 — Find a slow hop with distributed tracing

**Environment:** `istio` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Istio playground](https://kodekloud.com/playgrounds/playground-k8s-with-istio). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates ckne-21 only. A compatible tracing collector/Jaeger and instrumented multi-service demo with a deliberately slow downstream hop are not provided automatically.

From the repository root, with host tools installed:

```bash
./lab.sh env istio --yes
```


```bash
./lab.sh setup 21 --yes
kubectl config current-context
./lab.sh shell 21
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-21`. Use normal `kubectl -n ckne-21` outside that shell.

## 2. Your task

Use distributed traces to investigate a slow request.

1. Install a tracing-enabled multi-service demo and Jaeger/collector for your Istio version; ensure trace context propagates across service hops.
2. Generate requests through the demo, including the known slow hop.
3. Export one complete Jaeger API JSON trace to `trace.json` in the exercise directory. It must contain spans and process service names under data[0], not just a screenshot.
4. Find the service associated with the longest span; record its name as `SLOW_SERVICE=...` in `answer.env`. Explain manually whether the longest span is inclusive of downstream time.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get pods,svc -A | grep -Ei 'jaeger|otel|tracing|productpage|reviews'
k get pods,svc
kubectl -n istio-system get pods
```

## 4. Check your progress

The automated checker evaluates:
- Trace has at least two spans
- Trace covers at least two services
- Recorded service matches longest span

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 21 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 21
./lab.sh solution 21
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 21 --yes
# To restart instead:
# ./lab.sh reset 21 --yes
```

## Limitations and manual verification

MANUAL PREREQUISITE: follow https://istio.io/latest/docs/tasks/observability/distributed-tracing/. The longest span is a learning proxy, not proof of root cause. Remove any manually installed demo/telemetry resources separately when finished.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
