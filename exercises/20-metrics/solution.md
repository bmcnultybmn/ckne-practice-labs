# Reference solution — learn the steps

**Memory aid: Forward → Scrape → Choose → Record.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 20
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Find an agent

```bash
kubectl -n kube-system get pods -l k8s-app=cilium
```

## 2. Forward the metrics port in a second terminal

Leave this terminal running. Confirm the agent's actual metrics port if forwarding fails.

```bash
kubectl -n kube-system port-forward ds/cilium 19962:9962
```

## 3. Save and inspect metrics in the lab shell

```bash
curl -fsS http://127.0.0.1:19962/metrics > metrics.txt
grep '^cilium_' metrics.txt | head -20
```

## 4. Choose a counter and write the answer

Write METRIC= followed by the actual metric name only, without labels. Generate traffic and compare counter values manually. Stop port forwarding with Ctrl+C.

```bash
nano answer.env
cat answer.env
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 20 --verbose
```

**Limitations:** Raw metrics exercise, not a full Prometheus deployment; counter changes are manual follow-ups.

The original automation remains in solve.sh; use `./lab.sh solve 20 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
