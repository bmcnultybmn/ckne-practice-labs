# Reference solution — learn the steps

**Memory aid: Expose → NodePort → Test.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 06
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Create the internal Service

```bash
k expose deployment web --port=8080 --target-port=80
```

## 2. Create the NodePort Service

In spec.ports, change nodePort to 30081. Leave clusterIP and other fields intact.

```bash
k expose deployment web --name=web-node --type=NodePort --port=80 --target-port=80
k edit svc web-node
```

## 3. Inspect and test

```bash
k get svc,endpointslice
k exec allowed -- curl --max-time 6 http://web:8080
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 06 --verbose
```


The original automation remains in solve.sh; use `./lab.sh solve 06 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
