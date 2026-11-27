# F14 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get ciliumendpoint allowed -o yaml
./coursework/cilium/lab.sh agent allowed cilium-dbg endpoint list
```

Check again: `./coursework/cilium/lab.sh check F14`.
