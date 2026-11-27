# Lab 05: Add a secondary network interface

Environment: `multus` | Tutorial, not timed.

Create a NetworkAttachmentDefinition called extra-net using a bridge named cknebr0 and host-local IPAM in 192.168.77.0/24. Create pod dual with that attachment, then verify net1.

## Completion checklist
- Attachment exists
- Pod has second interface
- Secondary address allocated

Run `./lab.sh check 05` from the repository root.
Multus thick installation and secondary plugin binaries need live validation; if bridge/host-local are absent install the standard CNI plugins on the lab nodes.
