# Solution — NodePort

```bash
kubectl --context "$B" -n ckne-mc-07 patch svc inventory --type=merge -p '{"spec":{"type":"NodePort"}}'
kubectl --context "$B" get nodes -o wide
kubectl --context "$B" -n ckne-mc-07 get svc inventory
ip=$(kubectl --context "$B" get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
port=$(kubectl --context "$B" -n ckne-mc-07 get svc inventory -o jsonpath='{.spec.ports[0].nodePort}')
kubectl --context "$B" -n ckne-mc-07 exec probe -- wget -T 5 -qO- "http://$ip:$port"
kubectl --context "$A" -n ckne-mc-07 get svc inventory
printf 'B node=%s\nB nodeport=%s\n' "$ip" "$port" > "$MC_STATE/answers/07.txt"
```

NodePort publishes a service at node addresses, subject to routing, policy and the CNI/service implementation. It does not configure multi-cluster routing. Adopted environments that block Pod-to-NodePort traffic may fail this live check; use the standard Kind pair.

Run `bash lab.sh check 07` to validate your work, then `bash lab.sh cleanup 07 --yes`.
