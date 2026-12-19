# Q18 — Diagnose a stateful TCP connection (20 minutes)

1. `bash setup.sh` creates namespace `net-revision-18`, a TCP echo-like HTTP backend `backend`, and a toolbox Pod `probe` with NET_ADMIN/NET_RAW.
2. Inspect TCP connection state with `conntrack` while generating requests from `probe` to `backend:80`. Identify **orig source, destination, destination port, protocol and state**.
3. Save a conntrack snapshot containing the backend TCP flow to `/tmp/ckne18-conntrack.txt` **inside probe**.
4. Run `bash check.sh`.

**Hints:** Use `kubectl exec`; tooling is preinstalled in the probe. There are deliberately no modifications to networking policy required. Avoid altering host firewall rules.
