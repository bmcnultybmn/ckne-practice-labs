# Reference solution — learn the steps

**Memory aid: Node → Target → Policy → Source.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 14
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Identify the worker and target

```bash
kubectl get nodes -o wide
cat target.txt
cat policy.yaml
```

## 2. Label the selected worker

Replace WORKER_NAME with the actual worker node name.

```bash
kubectl label node WORKER_NAME ckne-egress=true --overwrite
```

## 3. Create and apply a local policy copy

In the copy replace TARGET_IP with the address from target.txt and LAB_NAMESPACE with ckne-14. Review the gateway selector and source selection.

```bash
cp policy.yaml policy-local.yaml
nano policy-local.yaml
kubectl apply -f policy-local.yaml
```

## 4. Check the external traffic

Run the checker to generate traffic and verify the observed source IP. Remove policy-local.yaml after practice.

```bash
docker logs --tail 10 ckne14-target
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 14 --verbose
```

**Limitations:** Requires Docker access, reachable external target and kernel support.

The original automation remains in solve.sh; use `./lab.sh solve 14 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
