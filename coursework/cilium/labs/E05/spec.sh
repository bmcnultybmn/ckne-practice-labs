mode=write
prepare(){
cat <<'YAML' | k apply -f -
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: broad-allow
  namespace: ckne-course
spec:
  endpointSelector:
    matchLabels:
      app: web
  ingress:
  - fromEntities:
    - all
YAML
}
evaluate(){
  criterion 'Original retained' 'k get cnp broad-allow >/dev/null'
  criterion 'Deny exists' 'k get cnp web-deny >/dev/null'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
