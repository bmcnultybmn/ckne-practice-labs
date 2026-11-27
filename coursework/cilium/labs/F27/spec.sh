mode=write
prepare(){
cat <<'YAML' | k apply -f -
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: web-access
  namespace: ckne-course
spec:
  endpointSelector:
    matchLabels:
      app: web
  ingress:
  - fromEndpoints:
    - matchLabels:
        role: allowed
    toPorts:
    - ports:
      - port: "81"
        protocol: TCP
YAML
}
evaluate(){
  criterion 'Port 80' 'eq "$(k get cnp web-access -o jsonpath='\''{.spec.ingress[0].toPorts[0].ports[0].port}'\'')" 80'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
