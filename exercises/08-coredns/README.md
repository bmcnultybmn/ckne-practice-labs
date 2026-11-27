# Lab 08: Create a custom CoreDNS hostname

Environment: `standard` | Tutorial, not timed.

Add a CoreDNS hosts entry mapping `ckne-web.test` to the web Service IP. Preserve existing Kubernetes DNS, then resolve and reach that hostname from the client.

## Completion checklist
- Custom hostname configured
- Custom hostname works
- Ordinary DNS still works

Run `./lab.sh check 08` from the repository root.
Cluster-wide change: only on disposable playground. Cleanup restores original Corefile; do not run concurrent DNS labs.

## Setup and practice workflow

**Playground:** [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Profile: `standard`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Use a disposable cluster only: the exercise changes the shared CoreDNS ConfigMap. Setup saves the original configuration; do not overwrite that backup.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env standard --yes
./lab.sh setup 08 --yes
./lab.sh question 08
./lab.sh check 08
./lab.sh shell 08
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl -n kube-system get cm coredns -o yaml
kubectl -n kube-system get pods -l k8s-app=kube-dns
k get svc web -o wide
k exec allowed -- cat /etc/resolv.conf
k exec allowed -- curl -I --max-time 5 http://web
```

Inspect the existing Corefile and the Service IP; preserve the existing DNS plugins. Compare normal Service DNS with the custom hostname after making your change. Cleanup restores the original configuration.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 08 --verbose
./lab.sh hint 08
# Only if stuck, reveal the reference answer:
./lab.sh solution 08
# After completion, on the same disposable context:
./lab.sh cleanup 08 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 08 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
