# Cilium Egress Gateway — six progressive practical labs

Original learning exercises. Difficulty and time limits are estimates, not official CKNE content or pass predictions.

| Lab | Difficulty | Goal | Target time |
|---|---|---|---:|
| [01](01/QUESTION.md) | Warm-up | Select source, destination and gateway | 8 min |
| [02](02/QUESTION.md) | Warm-up | Use a real secondary node IP | 10 min |
| [03](03/QUESTION.md) | Exam-style | Enable feature, exclude Pod/Service CIDRs, verify | 15 min |
| [04](04/QUESTION.md) | Exam-style | CIDR exception, scope and default IP | 12 min |
| [05](05/QUESTION.md) | Simulator-style | Repair a broken policy and inspect BPF | 18 min |
| [06](06/QUESTION.md) | Simulator-style | Two namespaces and policies (two physical gateways in Kind only) | 22 min |

## KillerCoda playground (preferred for CKNE)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) and select **Playground Cilium Egress Gateway**. This is the existing two-node environment; do not install Kind in it. The standalone setup below is a separate alternative. Every numbered QUESTION.md page now contains the exact playground link, one paste-ready command for that question, its KillerCoda-specific requirements, relevant official documentation links, checker and cleanup. The same question-specific references also appear in the generated local QUESTION.md and terminal question output. For example, start lab 01 with:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 1 --yes && cd 01
```

The [KillerCoda adapter](killercoda.py) has not been live-tested. Its generated check/cleanup scripts use the adapter. Use a fresh disposable playground, and clean up before changing question numbers. The numbered standalone setup scripts are only for Kind.

## Standalone Kind environment for all six

Open the [KodeKloud Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu) or a disposable Ubuntu VM. Use the existing repository's [Cilium profile](../../environments/README.md#3-cilium--main-networking-environment--cilium). This creates a dedicated three-node Kind cluster (one control plane, two workers). Do **not** run this on a work cluster or on an existing managed Kubernetes playground. Docker, Python 3, kubectl, eBPF and working image downloads are required. If KodeKloud blocks BPFFS or privileged Kind nodes, use a full Ubuntu VM; do not bypass provider restrictions.

From the Ubuntu host terminal, as root (sudo -i if needed):

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
bash environments/install-ubuntu.sh
bash lab.sh env cilium --yes
cd exam-revision/egress-gateway/01
bash setup.sh --yes
cat QUESTION.md
```

Already cloned? Use `git pull --ff-only` from the repository root instead of cloning again. Already running the dedicated Cilium Kind environment? Skip the installer and environment bootstrap. Do not have another lab's egress policy active.

## Run and repeat — standalone Kind only

From the chosen numbered directory:

```bash
bash setup.sh --yes
cat QUESTION.md
cat environment.json
# Start timer, work with kubectl and consult docs.
bash check.sh
# Read solution.md only after trying.
bash cleanup.sh --yes
```

To collect the BPF tables without a solution spoiler: `bash maps.sh > evidence.txt`. Each check evaluates four two-point categories; use the results as feedback, then score yourself out of 8 for independence and speed. Repeat a question by cleaning it up and setting it up again.

The setup discovers the actual worker IPs and allocates an unused temporary secondary IP only on the dedicated Docker bridge when needed. Two external Nginx containers on the Kind bridge record source IPs (not Kubernetes Pods or Services). The check sends fresh HTTP requests, correlates log markers, validates negative controls and reads live BPF maps. The checker uses exact requested policy structures; functionally equivalent alternative selectors may require manual assessment. No internet endpoint is needed for traffic tests after the images are available.

Q03 deliberately toggles a cluster-wide ConfigMap flag and restarts the Cilium agents and operator. Cleanup restores that flag and removes lab resources. Use only one question at once. If setup is interrupted, try cleanup before another setup. If your disposable cluster was destroyed, remove the stale local state file /tmp/ckne-egress-revision-state.json only after verifying that the old cluster no longer exists.

**Validation status:** Python syntax and offline helper tests; not yet run on a live KodeKloud cluster. Docker bridge policies and kernel support may vary. Setup verifies baseline external connectivity and normal source IP before injecting faults. If it reports BLOCKED, don't spend study time debugging the infrastructure.

[Cilium Egress Gateway documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
