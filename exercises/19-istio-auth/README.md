# Lab 19 — Enforce mTLS and service account authorization

**Environment:** `istio` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Istio playground](https://kodekloud.com/playgrounds/playground-k8s-with-istio). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup enables sidecar injection in ckne-19, creates web and its Service, and creates allowed and denied clients with their own matching ServiceAccounts.

From the repository root, with host tools installed:

```bash
./lab.sh env istio --yes
```


```bash
./lab.sh setup 19 --yes
kubectl config current-context
./lab.sh shell 19
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-19`. Use normal `kubectl -n ckne-19` outside that shell.

## 2. Your task

Require authenticated mesh traffic and allow only the approved service account.

1. Create namespace-wide PeerAuthentication named strict with mTLS mode STRICT.
2. Create AuthorizationPolicy named web-access selecting app=web and allowing only the allowed ServiceAccount principal in ckne-19. Use the actual mesh trust domain (normally cluster.local).
3. Verify the allowed client gets a successful HTTP response from web.
4. Verify the denied client receives HTTP 403 rather than a DNS or connectivity failure.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get ns istio-system
kubectl -n istio-system get pods
k get pods -o wide
k get serviceaccounts
k get peerauthentication,authorizationpolicy
```

## 4. Check your progress

The automated checker evaluates:
- STRICT mTLS configured
- AuthorizationPolicy web-access exists
- Allowed identity succeeds
- Denied identity receives 403

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 19 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 19
./lab.sh solution 19
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 19 --yes
# To restart instead:
# ./lab.sh reset 19 --yes
```

## Limitations and manual verification

Requires sidecar-mode Istio, not ambient mode. Check injection and trust domain manually. Checker does not independently prove the exact AuthorizationPolicy selector/principal.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
