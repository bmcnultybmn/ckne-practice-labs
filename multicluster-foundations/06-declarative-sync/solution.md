# Solution — clean desired state

```bash
kubectl --context "$A" -n ckne-mc-06 get cm settings -o yaml
kubectl --context "$B" -n ckne-mc-06 get cm settings -o yaml
cat > /tmp/ckne-mc-settings.yaml <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: settings
  namespace: ckne-mc-06
data:
  mode: active
  version: v2
YAML
kubectl --context "$A" apply -f /tmp/ckne-mc-settings.yaml
kubectl --context "$B" apply -f /tmp/ckne-mc-settings.yaml
kubectl --context "$A" -n ckne-mc-06 get cm settings -o yaml
kubectl --context "$B" -n ckne-mc-06 get cm settings -o yaml
echo 'contexts=A,B' > "$MC_STATE/answers/06.txt"
```

Applying to one cluster does not reconcile the other. The clean manifest expresses shared intent without cluster-specific runtime metadata.

Run `bash lab.sh check 06` to validate your work, then `bash lab.sh cleanup 06 --yes`.
