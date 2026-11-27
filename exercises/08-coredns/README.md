# Lab 08 — Create a custom CoreDNS hostname

**Environment:** `standard` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates web, its Service and allowed client, and saves the original CoreDNS ConfigMap in original-coredns.json.

From the repository root, with host tools installed:

```bash
./lab.sh env standard --yes
```


```bash
./lab.sh setup 08 --yes
kubectl config current-context
./lab.sh shell 08
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-08`. Use normal `kubectl -n ckne-08` outside that shell.

## 2. Your task

Add a DNS alias while keeping existing Kubernetes DNS working.

1. Find the current ClusterIP of Service web in ckne-08.
2. Add a CoreDNS hosts entry for ckne-web.test pointing to that IP, retaining the existing Kubernetes DNS configuration and fallthrough.
3. Ensure the DNS change is loaded.
4. Verify allowed can reach http://ckne-web.test and still reach http://web.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl -n kube-system get cm coredns -o yaml
kubectl -n kube-system get pods -l k8s-app=kube-dns
k get svc web -o wide
k exec allowed -- cat /etc/resolv.conf
```

## 4. Check your progress

The automated checker evaluates:
- Corefile contains the custom hostname
- Custom hostname works
- Ordinary Service DNS still works

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 08 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 08
./lab.sh solution 08
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 08 --yes
# To restart instead:
# ./lab.sh reset 08 --yes
```

## Limitations and manual verification

Cluster-wide change: only use disposable training infrastructure; cleanup restores the original Corefile. Do not overwrite the backup or run concurrent DNS labs.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
