# Helm prerequisites — 20 practical exercises

## Step 0 — Launch the playground

Open [Killercoda Kubernetes Playground](https://killercoda.com/playgrounds/scenario/kubernetes). Start the standard two-node Kubernetes environment. In the terminal run `kubectl get nodes` and `helm version`. If Helm is unavailable, install it using the [official Helm installation instructions](https://helm.sh/docs/intro/install/). Then run the setup below. Alternatively, if you have access to the CKNE course, select **Playground Helm** on [this course page](https://killercoda.com/course/ckne).

**Goal:** manage existing Helm releases confidently before returning to Cilium. Work in order; these tasks are cumulative. Times exclude initial setup. Use Helm documentation freely. Do not edit Kubernetes resources directly unless instructed.

## Setup (once)

Run on a disposable Kubernetes playground with Helm and kubectl installed:

```bash
mkdir -p ~/helm-revision && cd ~/helm-revision && wget -q https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/helm-revision/setup.sh -O setup.sh && wget -q https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/helm-revision/check.sh -O check.sh && bash setup.sh
```

The local chart is `./chart`. Releases `existing` in `helm-lab` and `hidden` in `helm-other` are already deployed. The existing release uses two replicas, message preserve-me, and Service port 8080.

## Stage A — Discovery and installation

### 01 — Locate releases (3 min)
List deployed Helm releases across all namespaces. Save the normal table output to `01.txt`. It must include existing and hidden with their correct namespaces.

### 02 — Inspect a release (3 min)
Display the status of release existing in helm-lab. Save output to `02.txt`. Identify its deployment status, revision and namespace.

### 03 — Inspect user-supplied values (3 min)
Export only the user-supplied values of existing in helm-lab as YAML to `03.yaml`. Do not include chart defaults that were not supplied.

### 04 — Inspect computed values (3 min)
Export all computed values of existing as YAML to `04.yaml`, including defaults.

### 05 — Inspect installed manifests (4 min)
Export the release's stored Kubernetes manifests to `05.yaml`. It must contain its Deployment, Service and ConfigMap. Do not reconstruct them using kubectl.

### 06 — Add a chart repository (4 min)
Add https://helm.cilium.io/ under the name cilium, refresh its index and save the list of configured repositories to `06.txt`.

### 07 — Search chart versions (4 min)
Find available versions of cilium/cilium in your local repository index. Save the table, including multiple versions, to `07.txt`.

### 08 — Inspect chart defaults (4 min)
Export default values for cilium/cilium to `08.yaml` without installing it. Locate kube-proxy replacement and load-balancing settings in this file. Do not modify the cluster.

### 09 — Install a release (5 min)
Install ./chart as fresh in helm-lab. Use chart defaults. Wait for readiness.

### 10 — Override installation values (5 min)
Install ./chart as overrides in helm-lab. Set replicas to 2, message to hello-helm, Service port to 8081. Supply overrides on the command line.

## Stage B — Upgrading existing releases

### 11 — Upgrade using existing values (6 min)
Modify existing in helm-lab so its Deployment has 3 replicas. Keep message preserve-me and Service port 8080. Use Helm upgrade, not kubectl scale. Preserve other user-supplied settings. Do not uninstall the release.

### 12 — Upgrade a nested setting (5 min)
Enable feature.enabled for existing using Helm. Retain the 3 replicas, message and port from the preceding exercise. The existing-settings ConfigMap must report feature as the string true.

### 13 — Upgrade using a values file (6 min)
Create `13.yaml` containing only replicaCount: 4 and message: file-upgrade. Apply it to existing, preserving the enabled feature and port 8080.

### 14 — Preview an upgrade (5 min)
Preview an upgrade of existing to 5 replicas, preserving other settings, without changing the installed release. Save the Helm dry-run output to `14.txt`. Live replicas must remain 4.

### 15 — Release history (3 min)
Export Helm release history for existing as JSON to `15.json`. Identify the revision immediately preceding exercise 13.

### 16 — Rollback (5 min)
Roll existing back to the revision immediately preceding exercise 13. Expected state: 3 replicas, preserve-me, port 8080 and feature enabled. Do not create a replacement release.

### 17 — Reset values (5 min)
Upgrade existing using the chart defaults instead of previously supplied values. Expected state: 1 replica, message default, port 80, feature disabled.

## Stage C — Chart and lifecycle skills

### 18 — Render and validate (6 min)
Lint ./chart, then render it locally for a release named preview in helm-lab with 2 replicas and Service port 8082. Save rendered manifests to `18.yaml`. Do not install preview.

### 19 — Package a chart (4 min)
Package ./chart in the current directory. The resulting archive must be named training-web-0.1.0.tgz.

### 20 — Idempotent installation and cleanup (6 min)
Create or upgrade release final in helm-lab using ./chart, 2 replicas and message final-ready. Use a single Helm command that works whether the release exists or not. Wait for readiness. Uninstall fresh and overrides only. Keep existing and hidden.

## Marking

Run after each exercise, replacing 11 with the current exercise number:

```bash
bash check.sh 11
```

Run immediately after the exercise: later tasks intentionally change earlier release state. File-based checks are basic evidence checks, not proof of the exact command used. For tasks specifying a particular Helm method, retain your command in shell history for review.

## Reset

Run setup again to restore existing and hidden; remove extra lab releases and evidence files separately if you want a clean attempt. Use a fresh playground for a fully clean run.
