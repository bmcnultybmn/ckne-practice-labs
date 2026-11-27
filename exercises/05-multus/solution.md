# Reference solution — learn the steps

**Memory aid: Attachment → Pod → Interface.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 05
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Inspect the supplied YAML

Identify the NetworkAttachmentDefinition, bridge name, IPAM subnet and pod annotation. Re-create the YAML yourself for practice.

```bash
cat solution.yaml
kubectl get crd network-attachment-definitions.k8s.cni.cncf.io
```

## 2. Apply and wait

```bash
k apply -f solution.yaml
k wait --for=condition=Ready pod/dual --timeout=180s
```

## 3. Inspect interfaces

```bash
k exec dual -- ip addr
k describe pod dual
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 05 --verbose
```

**Limitations:** Multus thick plugin and bridge/host-local CNI binaries require live validation.

The original automation remains in solve.sh; use `./lab.sh solve 05 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
