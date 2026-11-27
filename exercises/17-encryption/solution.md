# Reference solution — learn the steps

**Memory aid: Values → Upgrade → Rollout → Verify.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 17
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Inspect the installed values

```bash
helm get values cilium -n kube-system
```

## 2. Enable WireGuard

Remember the two encryption values, not the long command.

```bash
helm upgrade cilium cilium/cilium -n kube-system \
  --version 1.20.0 --reuse-values \
  --set encryption.enabled=true \
  --set encryption.type=wireguard \
  --wait --timeout 8m
```

## 3. Restart and check the agents

```bash
kubectl -n kube-system rollout restart ds/cilium
kubectl -n kube-system rollout status ds/cilium --timeout=300s
kubectl -n kube-system exec ds/cilium -- cilium-dbg status
k exec allowed -- curl --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 17 --verbose
```

**Limitations:** Cluster-wide change. Checker validates configuration, agent state and reachability; not proof of all packet or node-level encryption.

The original automation remains in solve.sh; use `./lab.sh solve 17 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
