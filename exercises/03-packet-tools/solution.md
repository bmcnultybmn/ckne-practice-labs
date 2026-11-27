# Reference solution — learn the steps

**Memory aid: Enter → Inspect → Capture → Generate → Save.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 03
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Save the routes from the lab shell

```bash
k exec debug -- ip route > routes.txt
k exec -it debug -- bash
```

## 2. Inspect and start packet capture inside the pod

Leave tcpdump running. The -l flag flushes output line by line.

```bash
ip addr
ip route
tcpdump -l -nn -i any tcp port 80 > /tmp/trace.txt
```

## 3. Generate traffic in a second terminal

Switch back to the first terminal and press Ctrl+C. Type exit to leave the pod, returning to the lab shell.

```bash
kubectl -n ckne-03 exec debug -- curl http://web
```

## 4. Copy the capture to the lab directory

The files must be in the exercise folder, not inside the pod.

```bash
k exec debug -- cat /tmp/trace.txt > capture.txt
cat capture.txt
cat routes.txt
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 03 --verbose
```

**Limitations:** The checker matches text patterns, not provenance. The original automated solution remains available via solve.sh.

The original automation remains in solve.sh; use `./lab.sh solve 03 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
