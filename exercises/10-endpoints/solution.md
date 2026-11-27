# Reference solution — learn the steps

**Memory aid: Probe → Ready → Endpoint.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 10
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Inspect readiness

```bash
k get pods
k describe deploy web
k get endpointslice
```

## 2. Correct the probe

In the nginx container readinessProbe.httpGet, set path to / and port to 80. Retain the probe.

```bash
k edit deployment web
```

## 3. Wait and test

```bash
k rollout status deployment/web --timeout=180s
k get endpointslice
k exec allowed -- curl --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 10 --verbose
```


The original automation remains in solve.sh; use `./lab.sh solve 10 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
