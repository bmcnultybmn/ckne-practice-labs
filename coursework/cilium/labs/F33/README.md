# F33 — Restore missing DNS permission

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F33 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Existing egress policy allows web traffic but not DNS. Add CoreDNS permission.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get cnp client-egress -o yaml
kubectl -n ckne-course edit cnp client-egress
# Add the DNS rule below under spec.egress:
# - toEndpoints:
#     - matchLabels:
#         "k8s:io.kubernetes.pod.namespace": kube-system
#         "k8s:k8s-app": kube-dns
#     toPorts:
#     - ports:
#       - port: "53"
#         protocol: ANY
```

## Check

```bash
./coursework/cilium/lab.sh check F33
```

- Service DNS and HTTP work
- Policy retained

If a check fails, inspect the output and retry. 
