# Reference solution — learn the steps

**Memory aid: Labels → Policy → Test.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 04
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Inspect the policy and labels

```bash
k get pods --show-labels
k get networkpolicy web-ingress -o yaml
```

## 2. Edit the existing policy

Under spec.ingress, replace the incorrect source selector with the following YAML (preserve other fields):

```yaml
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: allowed
```

```bash
k edit networkpolicy web-ingress
```

## 3. Test both clients

Use the actual web pod IP in `k exec allowed -- curl --max-time 6 http://POD_IP` and repeat from denied. The first should succeed, the second should time out.

```bash
k get pods -o wide
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 04 --verbose
```


The original automation remains in solve.sh; use `./lab.sh solve 04 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
