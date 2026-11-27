# Lab 18: Configure Gateway TLS termination

Environment: `cilium` | Tutorial, not timed.

Create a self-signed TLS certificate for web.ckne.test, store it in Secret web-tls and configure an HTTPS Gateway secure with HTTPRoute to web. Prove a TLS request reaches the backend.

## Completion checklist
- TLS Secret has correct type
- HTTPS listener references Secret
- HTTPS reaches backend

Run `./lab.sh check 18` from the repository root.
The functional check uses -k because the certificate is self-signed; manually test certificate trust with --cacert. Never use -k in a production verification check.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Requires OpenSSL, Gateway API and the Cilium controller. Keep private keys inside the exercise directory and never commit them.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 18 --yes
./lab.sh question 18
./lab.sh check 18
./lab.sh shell 18
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
openssl version
kubectl get gatewayclass
k get gateway,httproute,svc
k get secrets
kubectl explain gateway.spec.listeners.tls
# After creating the certificate:
# openssl x509 -in tls.crt -noout -subject -dates -ext subjectAltName
```

Verify the certificate subject alternative name and HTTPS listener reference. Test TLS trust using curl --cacert and the intended hostname; the existing functional checker skips trust verification because the certificate is self-signed. Do not print or share the private key.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 18 --verbose
./lab.sh hint 18
# Only if stuck, reveal the reference answer:
./lab.sh solution 18
# After completion, on the same disposable context:
./lab.sh cleanup 18 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 18 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
