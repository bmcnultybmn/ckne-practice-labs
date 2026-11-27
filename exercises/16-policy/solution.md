# Reference solution — learn the steps

**Memory aid: Select → Allow → Deny → Test.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 16
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Read policy and labels

Identify the destination pod selector, source role selector and TCP port. Try writing the policy yourself first.

```bash
k get pods --show-labels
cat policy.yaml
```

## 2. Apply

```bash
k apply -f policy.yaml
```

## 3. Test both sides

The second request should time out, but DNS should still resolve.

```bash
k exec allowed -- curl --max-time 6 http://web
k exec denied -- curl --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 16 --verbose
```


The original automation remains in solve.sh; use `./lab.sh solve 16 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
