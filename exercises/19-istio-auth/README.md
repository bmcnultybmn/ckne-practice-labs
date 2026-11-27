# Lab 19: Enforce mTLS and service account authorization

Environment: `istio` | Tutorial, not timed.

In a sidecar-mode Istio mesh, enforce STRICT mTLS and allow only ServiceAccount allowed to call web. Verify an allowed request succeeds and a denied request returns HTTP 403.

## Completion checklist
- STRICT mTLS configured
- Authorization policy exists
- Allowed identity succeeds
- Denied identity receives 403

Run `./lab.sh check 19` from the repository root.
Use sidecar-mode Istio playground with automatic injection; ambient mode requires a different setup. Some playgrounds use a different trust domain.
