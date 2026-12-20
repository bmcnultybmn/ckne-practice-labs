# Lab 08 — API connectivity is not application connectivity

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 08`.

Both clusters have `inventory` and `probe` in `ckne-mc-08`. B's Service is already a NodePort.

1. Make a local request from A's probe to `inventory`.
2. Using B's API, discover one backend Pod IP and a node's InternalIP/NodePort.
3. From A's probe, attempt HTTP to B's Pod IP:80 and B's node IP:NodePort. Use a short timeout. These may succeed or fail depending on the underlying network; do not change routes or security policy.
4. Open a port-forward to B's Service on localhost:18080 and send a host request. Stop the forward when done.
5. Record the observed results (use `west` for the expected remote body, or `blocked` if you cannot obtain it):

```text
local=east
remote-nodeport=<west or blocked>
remote-podip=<west or blocked>
forward=west
mesh=no
```

Explain why being able to run kubectl against B does not prove that Pods in A can reach B.

Run `bash lab.sh setup 08` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 08`; use `bash lab.sh path 08` to locate the evidence file where requested.
