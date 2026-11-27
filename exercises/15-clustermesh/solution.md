# Reference solution — learn the steps

**Memory aid: Enable both → Wait both → Connect → Share.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 15
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Enable ClusterMesh in both clusters

```bash
cilium clustermesh enable --context kind-ckne-mesh1 --service-type NodePort
cilium clustermesh enable --context kind-ckne-mesh2 --service-type NodePort
```

## 2. Wait for both

```bash
cilium clustermesh status --context kind-ckne-mesh1 --wait
cilium clustermesh status --context kind-ckne-mesh2 --wait
```

## 3. Connect them

```bash
cilium clustermesh connect --context kind-ckne-mesh1 \
  --destination-context kind-ckne-mesh2
```

## 4. Share the Service in both clusters

```bash
kubectl --context kind-ckne-mesh1 -n ckne-15 annotate svc web service.cilium.io/global=true --overwrite
kubectl --context kind-ckne-mesh2 -n ckne-15 annotate svc web service.cilium.io/global=true --overwrite
cilium clustermesh status --context kind-ckne-mesh1
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 15 --verbose
```

**Limitations:** Two clusters require substantial memory. Global Services are distinct from Kubernetes MCS. Mesh remains enabled after cleanup.

The original automation remains in solve.sh; use `./lab.sh solve 15 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
