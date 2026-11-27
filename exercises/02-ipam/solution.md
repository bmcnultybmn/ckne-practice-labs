# Reference solution — learn the steps

**Memory aid: Mode → Node → IP → Record.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 02
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Find IPAM mode

```bash
kubectl -n kube-system get cm cilium-config -o yaml | grep ipam
```

## 2. Find worker CIDRs and pod placement

Record the first worker's CIDR for POD_CIDR. Compare the web pod's IP against its own scheduled node's CIDR.

```bash
kubectl get nodes
kubectl get nodes -o custom-columns=NAME:.metadata.name,CIDR:.spec.podCIDR
k get pods -o wide
```

## 3. Write your answer file

Enter three lines, substituting actual values: IPAM_MODE=..., POD_CIDR=..., POD_IP=.... No shell variables or jsonpath required.

```bash
nano answer.env
cat answer.env
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 02 --verbose
```

**Limitations:** Investigation drill only; changing CIDR allocation is not covered.

The original automation remains in solve.sh; use `./lab.sh solve 02 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
