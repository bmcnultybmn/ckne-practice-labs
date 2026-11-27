# Reference solution

From the lab directory, with the lab environment selected:

```bash
mode=$(kubectl -n kube-system get cm cilium-config -o jsonpath='{.data.ipam}')
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
cidr=$(kubectl get node "$worker" -o jsonpath='{.spec.podCIDR}')
ip=$(k get pod -l app=web -o jsonpath='{.items[0].status.podIP}')
printf 'IPAM_MODE=%s\nPOD_CIDR=%s\nPOD_IP=%s\n' "$mode" "$cidr" "$ip" > answer.env
```

Run the checker again after resources converge.
Investigation drill; modifying CIDR allocation itself is not covered in this lab.
