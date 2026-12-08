# Exercise 01 — Cilium: Service-specific load balancing

## Step 0 — Launch the playground

Open the [Killercoda CKNE course](https://killercoda.com/course/ckne) and select **Playground One Node (Cilium)**. Verify `helm list -n kube-system` shows the Cilium release and `kubectl get nodes` shows a Ready node. Check the starting settings below before running setup. Course access may require a paid membership.

**Time limit:** 12 minutes | **Total:** 10 marks

## Starting environment

Cilium is installed using the Helm release `cilium` in namespace `kube-system`. Kube-proxy replacement is enabled.

The following resources already exist in namespace `finance`:

| Resource | Name | Configuration |
|---|---|---|
| Deployment | payments | 3 replicas |
| Deployment | catalog | 2 replicas |
| Service | payments-svc | NodePort, TCP port 80, target port 80 |
| Service | catalog-svc | NodePort, TCP port 80, target port 80 |
| Pod | client | HTTP connectivity testing |

Cilium currently uses random load balancing by default, with Service-specific algorithm selection disabled.

## Question

**1. Configure Cilium (3 marks)**

Modify the existing Cilium Helm release so that individual Kubernetes Services can select their own load-balancing algorithm.

- The cluster-wide default load-balancing algorithm must remain **random**.
- Ensure all Cilium agent pods are running with the updated configuration.

**2. Configure the payments Service (3 marks)**

Configure the Service `payments-svc` in namespace `finance` to use the **Maglev** load-balancing algorithm.

- Configure the algorithm on the Service itself.
- Recreate this Service so that Cilium programs the new algorithm when the Service is created.
- Retain the Service name, namespace, NodePort type, TCP port 80, target port 80 and existing backend selector.

**3. Preserve connectivity (3 marks)**

- Leave the existing `catalog-svc` Service in namespace `finance` unchanged. It must continue to use random load balancing.
- HTTP requests from pod `client` to both `http://payments-svc` and `http://catalog-svc` must succeed.
- All Cilium DaemonSet pods must be ready.

**4. Verify the datapath (1 mark)**

Using Cilium agent diagnostic commands, locate the Maglev lookup table associated with the NodePort frontend of `finance/payments-svc`.

Save the command output identifying the relevant frontend and its Maglev table to `~/maglev/evidence.txt`.

Do not change either Deployment's replica count or pod selector.

## Setup

Run in a disposable, Helm-managed Cilium cluster with the starting settings described above:

```bash
mkdir -p ~/maglev && cd ~/maglev && wget -q https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/01-maglev/setup.sh -O setup.sh && wget -q https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/01-maglev/check.sh -O check.sh && bash setup.sh
```

## Marking

```bash
cd ~/maglev && bash check.sh
```

Nine marks are checked automatically; the final mark is awarded by inspecting the datapath evidence. The checker does not independently establish Helm provenance or validate every preservation requirement.

To repeat, use a fresh cluster or restore the original Helm configuration before running setup again.
