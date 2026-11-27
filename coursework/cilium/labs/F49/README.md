# F49 — Inspect BGP and egress API resources

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F49 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the Cilium BGP cluster config and egress gateway policy resource names. Enter the full plural CRD name for CiliumEgressGatewayPolicy.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl api-resources | grep -Ei 'ciliumbgp|ciliumegressgateway'
kubectl get crd | grep -Ei 'ciliumbgp|ciliumegressgateway'
```

## Check

```bash
./coursework/cilium/lab.sh check F49
```

- Egress CRD exists
- CRD name

If a check fails, inspect the output and retry. 
