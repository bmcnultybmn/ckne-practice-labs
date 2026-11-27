# Reference solution — learn the steps

**Memory aid: Request → Trace → Span → Record.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 21
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Verify the tracing environment

Install a tracing-enabled multi-service demo and Jaeger with a known slow hop, following https://istio.io/latest/docs/tasks/observability/distributed-tracing/.

```bash
kubectl get pods,svc -A | grep -Ei 'jaeger|otel|tracing|productpage|reviews'
```

## 2. Generate requests and export a trace

Open Jaeger, find the service trace, inspect the spans and export one complete trace JSON into trace.json in the exercise directory.

## 3. Record the slow service

Write SLOW_SERVICE= followed by the actual service name of the longest relevant span. Compare parent and child durations when interpreting the result.

```bash
nano answer.env
cat answer.env
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 21 --verbose
```

**Limitations:** Manual tracing stack prerequisite. Longest span is a learning proxy, not proof of root cause.

The original automation remains in solve.sh; use `./lab.sh solve 21 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
