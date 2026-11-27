# Reference solution — learn the steps

**Memory aid: Repo → Install → Ready.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 01
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Add the chart repository

```bash
helm repo add cilium https://helm.cilium.io/ --force-update
helm repo update
```

## 2. Install with the required settings

Remember the choices, not the version or flags. Keep kube-proxy for this lab.

```bash
helm upgrade --install cilium cilium/cilium -n kube-system \
  --version 1.20.0 \
  --set ipam.mode=kubernetes \
  --set operator.replicas=1 \
  --set kubeProxyReplacement=false \
  --wait --timeout 8m
```

## 3. Check the cluster and workload

```bash
kubectl get nodes
kubectl -n kube-system get ds cilium
kubectl wait --for=condition=Ready node --all --timeout=180s
k rollout status deploy/web --timeout=180s
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 01 --verbose
```

**Limitations:** Use only the dedicated bare cluster. Removing its CNI breaks connectivity.

The original automation remains in solve.sh; use `./lab.sh solve 01 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
