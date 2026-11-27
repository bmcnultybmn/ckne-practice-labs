# Reference solution — learn the steps

**Memory aid: Class → Gateway → Route → Status.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 11
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Inspect GatewayClass and manifests

Separate the Gateway listener from the HTTPRoute parentRefs and backendRefs. Try writing the two YAML documents yourself before using the reference.

```bash
kubectl get gatewayclass
cat solution.yaml
```

## 2. Apply the configuration

```bash
k apply -f solution.yaml
```

## 3. Check acceptance and routing

```bash
k describe gateway public
k describe httproute web-route
k get svc
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 11 --verbose
```

**Limitations:** Use the generated Gateway Service for testing; the checker verifies connectivity.

The original automation remains in solve.sh; use `./lab.sh solve 11 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
