# Reference solution

From the lab directory, with the lab environment selected:

```bash
ip=$(json svc web '{.spec.clusterIP}')
python3 - "$ip" <<'EOF'
import json,sys
p=json.load(open('original-coredns.json')); c=p['data']['Corefile']; i=c.index('{')+1
c=c[:i]+f'\n    hosts {{\n        {sys.argv[1]} ckne-web.test\n        fallthrough\n    }}\n'+c[i:]
json.dump({'data':{'Corefile':c}},open('patch.json','w'))
EOF
kubectl -n kube-system patch cm coredns --type=merge --patch-file patch.json
kubectl -n kube-system rollout restart deployment/coredns
kubectl -n kube-system rollout status deployment/coredns --timeout=180s
```

Run the checker again after resources converge.
Cluster-wide change: only on disposable playground. Cleanup restores original Corefile; do not run concurrent DNS labs.
