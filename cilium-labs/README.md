# Cilium mini-labs — beginner track

Practice first. Learn one skill, check it, then move on. These are the first ten guided micro-labs, not mock exam questions. Most are intended to take only a few minutes. No answer files, no lab shell, and no environment rebuild between exercises.

## One-time setup

Use your existing disposable Kind Cilium cluster from the course. If you completed lab 01 and have a working bare-profile cluster with Cilium, that is fine too. From the repository root:

```bash
git pull --ff-only
kubectl config current-context
kubectl -n kube-system get ds cilium
./cilium-labs/lab.sh start --yes
```

The runner accepts only kind-ckne-cilium and kind-ckne-bare. Cilium and all nodes must be Ready. If you do not have a working cluster yet, use the [Cilium environment setup](../environments/README.md) on a suitable Ubuntu playground/VM. If you already have a working supported cluster, do not rebuild it.

Start creates a dedicated ckne-mini namespace, one web Deployment, and two client pods. It deliberately does not create a Service or policy. It reuses existing resources when rerun. Nothing is installed into kube-system by this mini-track.

## Labs (in order)

| Lab | Skill | Difficulty |
|---|---|---|
| [01](labs/01.md) | Find Cilium | Very easy |
| [02](labs/02.md) | Count the agents | Very easy |
| [03](labs/03.md) | Find an agent pod | Very easy |
| [04](labs/04.md) | Find the IPAM mode | Very easy |
| [05](labs/05.md) | Inspect kube-proxy replacement | Very easy |
| [06](labs/06.md) | Find the web pod IP | Very easy |
| [07](labs/07.md) | Find the pod's node CIDR | Very easy |
| [08](labs/08.md) | Create a Service | Very easy |
| [09](labs/09.md) | Test traffic through the Service | Very easy |
| [10](labs/10.md) | Allow only one client | Easy |

To display a question:

```bash
./cilium-labs/lab.sh 01
```

Run the suggested commands in the same terminal, then:

```bash
./cilium-labs/lab.sh check 01
```

For observation exercises, the checker prompts for your answer and compares it to live cluster state. For configuration exercises, it checks resources and behaviour directly. No arbitrary text files to save. A wrong answer is simply a retry. For convenience, you may also pass a single answer as an argument (e.g. check 01 kube-system).

After lab 10, redo the track without looking at commands. Only after this beginner track feels natural, progress to less-guided Cilium policy, Hubble, IPAM and service troubleshooting drills, then the original full exercises. The intermediate and advanced mini-labs are planned, not yet implemented.

## Reset or finish

Only when you want to restart the beginner track:
```bash
./cilium-labs/lab.sh reset --yes
```

When finished:
```bash
./cilium-labs/lab.sh cleanup --yes
```

Reset/cleanup remove only namespace ckne-mini. Never run them in a non-disposable cluster. The beginner track has not been live-tested against your playground; the checks require working kubectl, Cilium and outbound image access. No claim is made about exact exam tasks.
