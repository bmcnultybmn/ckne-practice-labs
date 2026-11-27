# Reference solution — learn the steps

**Memory aid: Allow → Deny → Observe → Save.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 22
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Generate both flows

The denied command should time out. Repeat as needed to create recent flows.

```bash
k exec allowed -- curl --max-time 6 http://web
k exec denied -- curl --max-time 6 http://web
```

## 2. Find the Cilium agents

Choose the agents on the nodes hosting the clients and web pod. If needed, inspect every agent.

```bash
kubectl -n kube-system get pods -l k8s-app=cilium
k get pods -o wide
```

## 3. Save flows from each relevant agent

Replace CILIUM_POD with the actual agent name. For the next relevant agent repeat with >> flows.txt to append rather than overwrite. Check forwarded and dropped verdicts; generate new traffic if the ring buffer no longer contains them.

```bash
kubectl -n kube-system exec CILIUM_POD -- hubble observe --namespace ckne-22 --last 100 > flows.txt
cat flows.txt
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 22 --verbose
```

**Limitations:** Text checks are pattern-based; review actual source/destination and verdict.

The original automation remains in solve.sh; use `./lab.sh solve 22 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
