# Q19 — Find which backend receives traffic (25 minutes)

1. Run `bash setup.sh`: namespace `net-revision-19` contains `sender` and three receivers `receiver-1`, `receiver-2`, `receiver-3`.
2. Sender repeatedly sends HTTP traffic to exactly one receiver.
3. Capture packets from sender's network namespace and determine the target from its destination IP.
4. Save the **receiver name only** in `answer.txt` in this directory (e.g. `receiver-2`).
5. Run `bash check.sh`. You may examine Pod IPs; do not read `target.txt` before answering.

Do not change the receiver Deployments. For a live capture, run `kubectl exec sender -- tcpdump -ni any tcp port 80` for several seconds.
