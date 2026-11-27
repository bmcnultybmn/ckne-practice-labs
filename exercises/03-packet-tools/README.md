# Lab 03 — Investigate traffic using Linux network tools

**Environment:** `standard` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates the web deployment, its Service, allowed client and a netshoot pod called debug in ckne-03.

From the repository root, with host tools installed:

```bash
./lab.sh env standard --yes
```


```bash
./lab.sh setup 03 --yes
kubectl config current-context
./lab.sh shell 03
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-03`. Use normal `kubectl -n ckne-03` outside that shell.

## 2. Your task

Capture real HTTP traffic from debug to web and save readable evidence.

1. Inspect the debug pod's interfaces and routes.
2. Save its routing table as `routes.txt` in the exercise directory.
3. Start a text packet capture inside debug using TCP port 80 and generate an HTTP request from that pod to `http://web` in a second terminal.
4. Stop the capture and save its text as `capture.txt` in the exercise directory. Use numeric addresses/ports so port 80 appears in the output.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k exec debug -- ip addr
k exec debug -- ip route
k exec debug -- tcpdump -D
k exec debug -- curl -I --max-time 5 http://web
```

## 4. Check your progress

The automated checker evaluates:
- Saved route table contains a default or Ethernet route
- Saved capture contains TCP flags
- Saved capture includes port 80

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 03 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.
### Alternative: check your work inside the debug pod

From the exercise directory run `./check-pod.sh`. It checks the live route table and saved text capture inside debug (tries /tmp/trace.txt, /tmp/trace, /tmp/capture.txt and capture.txt). If needed pass the exact path: `./check-pod.sh /tmp/mycapture.txt`. This is separate from the original saved-file checklist; it does not establish that routes.txt was saved. To copy a pod capture out, run `kubectl -n ckne-03 exec debug -- cat /tmp/trace.txt > capture.txt` from this exercise directory.


## 5. If stuck

From the repository root:

```bash
./lab.sh hint 03
./lab.sh solution 03
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 03 --yes
# To restart instead:
# ./lab.sh reset 03 --yes
```

## Limitations and manual verification

Capture with a bounded packet count or stop with Ctrl+C. The checker tests text patterns rather than capture provenance. iptables inspection is optional follow-up.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
