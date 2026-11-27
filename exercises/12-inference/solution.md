# Reference solution — learn the steps

**Memory aid: Controller → Pool → Route → Request.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 12
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Verify manual prerequisites

Install a compatible inference controller, endpoint picker and Gateway first. The base Cilium profile alone cannot do inference routing. Follow https://gateway-api-inference-extension.sigs.k8s.io/guides/.

```bash
kubectl get gatewayclass
kubectl get crd | grep -i inference
k get gateway inference
```

## 2. Review the pool and route

Edit the templates to match the installed controller and endpoint picker; confirm the model selector and port 8000.

```bash
cat pool.yaml
cat route.yaml
```

## 3. Apply and inspect

```bash
k apply -f pool.yaml
k apply -f route.yaml
k describe httproute
k get inferencepool -o yaml
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 12 --verbose
```

**Limitations:** Manual prerequisite remains. Mock nginx backends are not LLMs; acceptance alone does not establish working model routing.

The original automation remains in solve.sh; use `./lab.sh solve 12 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
