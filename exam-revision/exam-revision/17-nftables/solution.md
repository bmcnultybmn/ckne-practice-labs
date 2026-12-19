# Reference approach — inspect only after attempting

Edit the existing Deployment. Add to `spec.template.spec`:

```yaml
initContainers:
- name: redirect
  image: alpine:3.20
  restartPolicy: Always
  securityContext:
    capabilities:
      add: ["NET_ADMIN"]
  command:
  - /bin/sh
  - -ec
  - |
    apk add --no-cache nftables
    nft add table ip nat
    nft 'add chain ip nat prerouting { type nat hook prerouting priority dstnat; policy accept; }'
    nft add rule ip nat prerouting tcp dport 8080 redirect to :80
    nft list ruleset
    sleep infinity
```

The netfilter PREROUTING hook runs for packets entering the Pod's network namespace. Verify with `kubectl -n net-revision-17 logs deploy/proxy-app -c redirect`, then `bash check.sh`. Native sidecar support requires Kubernetes v1.29+; environment must permit NET_ADMIN.
