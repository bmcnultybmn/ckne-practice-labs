# Lab 06: Create ClusterIP and NodePort Services

Environment: `standard` | Tutorial, not timed.

Expose web internally as web on TCP port 8080 targeting port 80. Create a second Service web-node on port 80, NodePort 30081. Both must select the deployment.

## Completion checklist
- ClusterIP type and port
- HTTP through ClusterIP
- NodePort configured

Run `./lab.sh check 06` from the repository root.
