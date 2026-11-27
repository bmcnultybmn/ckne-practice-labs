# Reference solution — learn the steps

**Memory aid: Inspect → Expose → Save.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 07
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Check replacement configuration

```bash
kubectl -n kube-system get ds
kubectl -n kube-system get cm cilium-config -o yaml | grep -i kube-proxy
```

## 2. Expose the workload

```bash
k expose deployment web --port=80
k get svc,endpointslice
```

## 3. Save status and test

```bash
kubectl -n kube-system exec ds/cilium -- cilium-dbg status > status.txt
cat status.txt
k exec allowed -- curl --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 07 --verbose
```

**Limitations:** Verification exercise, not a live migration.

The original automation remains in solve.sh; use `./lab.sh solve 07 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
