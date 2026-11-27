# F48 — Inspect WireGuard configuration

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F48 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Read enable-wireguard from cilium-config (if missing, enter unset).

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n kube-system get cm cilium-config -o yaml | grep -i wireguard || true
```

## Check

```bash
./coursework/cilium/lab.sh check F48
```

- WireGuard setting

If a check fails, inspect the output and retry. 
