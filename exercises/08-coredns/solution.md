# Reference solution — learn the steps

**Memory aid: IP → Corefile → Restart → Resolve.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 08
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Find the Service IP

```bash
k get svc web -o wide
kubectl -n kube-system get cm coredns -o yaml
```

## 2. Edit the Corefile

Inside the existing .:53 server block add a hosts plugin with the actual Service IP:

```text
hosts {
    SERVICE_IP ckne-web.test
    fallthrough
}
```
Replace SERVICE_IP; if a hosts block already exists, add the entry there. Keep the Kubernetes DNS plugin and existing settings.

```bash
kubectl -n kube-system edit cm coredns
```

## 3. Restart DNS and test

```bash
kubectl -n kube-system rollout restart deployment/coredns
kubectl -n kube-system rollout status deployment/coredns --timeout=180s
k exec allowed -- curl --max-time 6 http://ckne-web.test
k exec allowed -- curl --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 08 --verbose
```

**Limitations:** Cluster-wide change. Cleanup restores the original Corefile. Never run in a shared cluster.

The original automation remains in solve.sh; use `./lab.sh solve 08 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
