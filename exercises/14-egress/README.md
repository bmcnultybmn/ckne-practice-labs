# Lab 14: Configure a Cilium egress gateway

Environment: `cilium` | Tutorial, not timed.

Select one worker as gateway by lab label. Route traffic from pod allowed to an external target on the Kind Docker network via that gateway, using CiliumEgressGatewayPolicy. Verify the actual external source address.

## Completion checklist
- Gateway node selected
- Egress policy exists
- External HTTP works
- Target sees gateway node source IP

Run `./lab.sh check 14` from the repository root.
Requires Docker access and external target reachability on Kind network; feature may depend on kernel capabilities. The policy is scoped to this lab namespace.
