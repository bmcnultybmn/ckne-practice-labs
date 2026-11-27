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
      rules:
        http:
        - method: "GET"
          path: "/"
YAML
}
evaluate(){
  criterion 'New path allowed' 'http_is allowed http://web/index.html 200'
  criterion 'Root denied' 'http_is allowed http://web/ 403'
}
