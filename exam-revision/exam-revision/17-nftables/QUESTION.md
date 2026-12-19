# Q17 — Port redirection with nftables (20 minutes)

**Environment:** disposable Kubernetes cluster with working internet access for pulling images. This is a mock-inspired original question, not a simulator reproduction.

1. Run `bash setup.sh`. It creates namespace `net-revision-17`, Deployment `proxy-app` (nginx listening on port 80) and Service `proxy-svc` mapping port 1234 to targetPort 8080. The Service initially cannot connect.
2. Repair the Deployment without changing the Service ports, nginx configuration, or application container. Use an **Alpine native sidecar** (`initContainers` entry with `restartPolicy: Always`) called `redirect`, install `nftables` and configure IPv4 TCP port **8080→80** in the shared Pod network namespace. The sidecar must persist to keep its netfilter rule active across Pod lifetime, and must have `NET_ADMIN` but not privileged mode.
3. Prove from another pod that `http://proxy-svc:1234/` returns the nginx welcome page.
4. Run `bash check.sh`.

> Important: a conventional one-shot initContainer runs and exits **before** the app starts and is not guaranteed to preserve rules for the Pod's netns in all runtime implementations. A native sidecar shares the Pod network namespace while remaining running. The provided task tests a safe exam-oriented pattern for this scenario.

Do not open `solution.md` before attempting.
