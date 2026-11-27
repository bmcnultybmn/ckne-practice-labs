# Reference solution — learn the steps

**Memory aid: Labels → Ports → Endpoints → Curl.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 09
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Compare Service and pods

```bash
k get pods --show-labels
k describe svc web
k get endpointslice
```

## 2. Edit the Service

Set spec.selector.app to web and spec.ports[0].targetPort to 80. Keep port 80 and TCP.

```bash
k edit svc web
```

## 3. Test

```bash
k get endpointslice
k exec allowed -- curl --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 09 --verbose
```


The original automation remains in solve.sh; use `./lab.sh solve 09 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
