# Lab 03: Investigate traffic using Linux network tools

Environment: `standard` | Tutorial, not timed.

Capture HTTP traffic from the debug pod to web. Save a readable packet trace in `capture.txt`, and the debug pod route table in `routes.txt`.

## Completion checklist
- Route table saved
- TCP traffic captured
- Port 80 visible in trace

Run `./lab.sh check 03` from the repository root.
Text checks confirm expected output patterns, not provenance; inspect capture manually. iptables inspection is a follow-up, not a scored task.

## Setup and practice workflow

**Playground:** [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Profile: `standard`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Requires the netshoot debug pod created by setup; verify packet capture permission. No host-level firewall modifications are needed.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env standard --yes
./lab.sh setup 03 --yes
./lab.sh question 03
./lab.sh check 03
./lab.sh shell 03
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get pods,svc -o wide
k exec debug -- ip addr
k exec debug -- ip route
k exec debug -- tcpdump -D
k exec debug -- curl -I --max-time 5 http://web
```

Use two terminals: in the lab shell start a bounded tcpdump capture with a TCP/HTTP filter and redirect its output to capture.txt; generate HTTP traffic in the second terminal using kubectl -n ckne-03 exec debug -- curl http://web. Save the route table to routes.txt. Use timeout or a packet count to avoid hanging. The checker tests the saved evidence, not capture provenance.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 03 --verbose
./lab.sh hint 03
# Only if stuck, reveal the reference answer:
./lab.sh solution 03
# After completion, on the same disposable context:
./lab.sh cleanup 03 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 03 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.

### Check directly inside the debug pod

From the control-plane terminal, inside this exercise directory:

```bash
./check-pod.sh
```

Or from the repository root:

```bash
./exercises/03-packet-tools/check-pod.sh
```

The script runs its checks inside pod `debug` in namespace `ckne-03`. It looks for the existing capture at `/tmp/trace.txt`, `/tmp/trace`, `/tmp/capture.txt` or `capture.txt`. If you saved it somewhere else, supply the path:

```bash
./check-pod.sh /tmp/mycapture.txt
```

It checks the live route table, TCP flags and port 80 in your existing text capture, and reports remaining objectives. It does not generate traffic or alter your files. For the original saved-file checklist, copy the evidence into this exercise directory and run `./check.sh` (equivalent to `../../lab.sh check 03`). A live route check does not establish that routes.txt was saved. Neither checker establishes capture provenance. The pod checker is not yet live-tested in KodeKloud.
