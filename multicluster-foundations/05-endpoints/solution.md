# Solution — Service selector

```bash
kubectl --context "$A" -n ckne-mc-05 exec probe -- wget -T 3 -qO- http://inventory
kubectl --context "$B" -n ckne-mc-05 exec probe -- wget -T 3 -qO- http://inventory
kubectl --context "$B" -n ckne-mc-05 get svc inventory -o yaml
kubectl --context "$B" -n ckne-mc-05 exec probe -- nslookup inventory
kubectl --context "$B" -n ckne-mc-05 get endpointslice -l kubernetes.io/service-name=inventory -o wide
kubectl --context "$B" -n ckne-mc-05 get pods --show-labels
kubectl --context "$B" -n ckne-mc-05 patch svc inventory --type=merge -p '{"spec":{"selector":{"app":"inventory"}}}'
kubectl --context "$B" -n ckne-mc-05 get endpointslice -l kubernetes.io/service-name=inventory -o wide
kubectl --context "$B" -n ckne-mc-05 exec probe -- wget -T 5 -qO- http://inventory
```

A Service can resolve correctly while having no ready endpoints. Compare the selector with actual Pod labels, then recheck EndpointSlices and traffic.

Run `bash lab.sh check 05` to validate your work, then `bash lab.sh cleanup 05 --yes`.
