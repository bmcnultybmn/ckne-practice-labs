# Solution — reachability

```bash
kubectl --context "$A" -n ckne-mc-08 exec probe -- wget -T 3 -qO- http://inventory
podip=$(kubectl --context "$B" -n ckne-mc-08 get pods -l app=inventory -o jsonpath='{.items[0].status.podIP}')
nodeip=$(kubectl --context "$B" get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
port=$(kubectl --context "$B" -n ckne-mc-08 get svc inventory -o jsonpath='{.spec.ports[0].nodePort}')
kubectl --context "$A" -n ckne-mc-08 exec probe -- wget -T 3 -qO- "http://$podip:80"
kubectl --context "$A" -n ckne-mc-08 exec probe -- wget -T 3 -qO- "http://$nodeip:$port"
```

In a second lab shell (source activate.sh there):

```bash
kubectl --context "$B" -n ckne-mc-08 port-forward svc/inventory 18080:80
```

In the first shell:

```bash
curl -fsS --max-time 5 http://127.0.0.1:18080
```

Stop the forward with Ctrl-C. Record your observed outcomes in the file from `bash lab.sh path 08`. Port-forward uses API-server-mediated forwarding, so it is not proof of A-to-B Pod routing. A successful NodePort test also does not establish a mesh.

Run `bash lab.sh check 08` to validate your work, then `bash lab.sh cleanup 08 --yes`.
