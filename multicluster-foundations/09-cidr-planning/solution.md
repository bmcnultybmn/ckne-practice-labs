# Solution — CIDRs

```bash
for c in "$A" "$B"; do
  kubectl --context "$c" get nodes -o wide
  kubectl --context "$c" get nodes -o custom-columns=NODE:.metadata.name,PODCIDR:.spec.podCIDR
  kubectl --context "$c" -n default get svc kubernetes
done
```

Plan 2 is non-overlapping. In plan 1, all of 10.40.5.0/24 is contained in 10.40.0.0/16. IPs in the intersection could refer to a Pod in either cluster; reachability is no longer unambiguous. In the fresh Kind setup the configured ranges are A 10.210.0.0/16 and 10.110.0.0/16, B 10.220.0.0/16 and 10.120.0.0/16. Actual node Pod CIDRs are smaller allocations within those ranges.

```bash
for side in A B; do
  c=${!side}
  cidrs=$(kubectl --context "$c" get nodes -o jsonpath='{range .items[*]}{.spec.podCIDR}{"\n"}{end}' | sort | paste -sd ',' -)
  echo "$side podCIDRs=$cidrs"
done > "$MC_STATE/answers/09.txt"
printf 'plan=2\nreason=non-overlapping\n' >> "$MC_STATE/answers/09.txt"
```

The built-in Service IP is just an address within a Service CIDR, not proof of its boundaries. A complete address plan also accounts for node networks and routing.

Run `bash lab.sh check 09` to validate your work, then `bash lab.sh cleanup 09 --yes`.
