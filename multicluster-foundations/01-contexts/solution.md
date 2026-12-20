# Solution — contexts

```bash
kubectl config current-context
kubectl config get-contexts
kubectl --context "$A" get nodes -o wide
kubectl --context "$B" get nodes -o wide
for c in "$A" "$B"; do
  kubectl --context "$c" config view --minify -o jsonpath='{.clusters[0].cluster.server}{"\n"}'
done
```

The context is the named combination of a cluster entry, user entry and optional namespace. `--context` selects a configured context. `--cluster` selects a cluster entry, not a context, and may leave the wrong credentials selected. Prefer explicit `--context`.

```bash
for side in A B; do
  c=${!side}
  echo "$side context=$c"
  echo "$side cluster=$(kubectl --context "$c" config view --minify -o jsonpath='{.contexts[0].context.cluster}')"
  echo "$side uid=$(kubectl --context "$c" get ns kube-system -o jsonpath='{.metadata.uid}')"
done > "$MC_STATE/answers/01.txt"
```

The UIDs should differ. No application changes were needed.

Run `bash lab.sh check 01` to validate your work, then `bash lab.sh cleanup 01 --yes`.
