# F07 — Find kube-proxy replacement

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F07 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Read the current kube-proxy replacement setting (true or false).

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n kube-system get cm cilium-config -o yaml | grep kube-proxy-replacement
kubectl -n kube-system get ds
```

## Check

```bash
./coursework/cilium/lab.sh check F07
```

- Replacement setting

If a check fails, inspect the output and retry. 
