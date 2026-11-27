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
        role: wrong
    toPorts:
    - ports:
      - port: "81"
        protocol: TCP
YAML
}
evaluate(){
  criterion 'Selector' 'eq "$(k get cnp web-access -o jsonpath='\''{.spec.ingress[0].fromEndpoints[0].matchLabels.role}'\'')" allowed'
  criterion 'Port' 'eq "$(k get cnp web-access -o jsonpath='\''{.spec.ingress[0].toPorts[0].ports[0].port}'\'')" 80'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
