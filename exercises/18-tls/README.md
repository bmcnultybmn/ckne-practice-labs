# Lab 18: Configure Gateway TLS termination

Environment: `cilium` | Tutorial, not timed.

Create a self-signed TLS certificate for web.ckne.test, store it in Secret web-tls and configure an HTTPS Gateway secure with HTTPRoute to web. Prove a TLS request reaches the backend.

## Completion checklist
- TLS Secret has correct type
- HTTPS listener references Secret
- HTTPS reaches backend

Run `./lab.sh check 18` from the repository root.
The functional check uses -k because the certificate is self-signed; manually test certificate trust with --cacert. Never use -k in a production verification check.
