# Lab 22: Audit permitted and denied network flows

Environment: `cilium` | Tutorial, not timed.

Install the supplied ingress policy, generate allowed and denied requests, and use Hubble to save forwarded and dropped flow evidence to flows.txt.

## Completion checklist
- Allowed request works
- Denied request blocked
- Forwarded flow captured
- Dropped flow captured

Run `./lab.sh check 22` from the repository root.
Hubble text evidence checks are pattern-based; they do not establish provenance. Review actual source/destination identities and verdicts.
