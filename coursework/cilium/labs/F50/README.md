# F50 — Inspect DNS and FQDN policy schema

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F50 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Use kubectl explain to locate the CiliumNetworkPolicy DNS rule and toFQDNs fields. Enter the field name used for DNS-derived destination IPs.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl explain ciliumnetworkpolicy.spec.egress.toFQDNs
kubectl explain ciliumnetworkpolicy.spec.egress.toPorts.rules.dns
```

## Check

```bash
./coursework/cilium/lab.sh check F50
```

- FQDN schema available
- Field name

If a check fails, inspect the output and retry. 
