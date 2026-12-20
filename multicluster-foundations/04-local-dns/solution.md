# Solution — cluster-local DNS

```bash
for c in "$A" "$B"; do
  kubectl --context "$c" -n ckne-mc-04 get svc inventory
  kubectl --context "$c" -n ckne-mc-04 exec probe -- nslookup inventory
  kubectl --context "$c" -n ckne-mc-04 exec probe -- wget -T 5 -qO- http://inventory
done
```

```bash
for side in A B; do
  c=${!side}
  echo "$side ip=$(kubectl --context "$c" -n ckne-mc-04 get svc inventory -o jsonpath='{.spec.clusterIP}')"
  echo "$side response=$(kubectl --context "$c" -n ckne-mc-04 exec probe -- wget -T 5 -qO- http://inventory)"
done > "$MC_STATE/answers/04.txt"
```

The normal Kubernetes DNS record is local to that cluster. A returns east; B returns west. The same service FQDN is not a global lookup.

Run `bash lab.sh check 04` to validate your work, then `bash lab.sh cleanup 04 --yes`.
