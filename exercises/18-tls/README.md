# Lab 18 — Configure Gateway TLS termination

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates web, its Service and allowed; Gateway API and OpenSSL are required. No TLS Secret or HTTPS Gateway exists yet.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 18 --yes
kubectl config current-context
./lab.sh shell 18
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-18`. Use normal `kubectl -n ckne-18` outside that shell.

## 2. Your task

Terminate HTTPS for web.ckne.test and route the request to the existing HTTP backend.

1. Generate a self-signed certificate and private key for DNS name web.ckne.test (include the subject alternative name).
2. Create TLS Secret web-tls in ckne-18.
3. Create Gateway secure using GatewayClass cilium, HTTPS listener on TCP 443, hostname web.ckne.test and TLS termination using web-tls.
4. Create HTTPRoute web-route attached to secure, matching web.ckne.test and forwarding to web:80. Test HTTPS through the generated Gateway Service cilium-gateway-secure.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
openssl version
kubectl get gatewayclass
k get gateway,httproute,svc
k get secrets
kubectl explain gateway.spec.listeners.tls
```

## 4. Check your progress

The automated checker evaluates:
- TLS Secret type correct
- HTTPS listener references web-tls
- HTTPS request reaches backend

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 18 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 18
./lab.sh solution 18
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 18 --yes
# To restart instead:
# ./lab.sh reset 18 --yes
```

## Limitations and manual verification

Never commit the private key. Checker uses curl -k for the self-signed certificate and does not validate trust. Manually inspect SAN and use --cacert with the intended hostname for trust verification. Inspect route/listener fields separately.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
