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
      - port: "80"
        protocol: TCP
YAML
}
evaluate(){
  criterion 'Policy absent' 'absent cnp web-access'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'http_is denied http://web 200'
}
