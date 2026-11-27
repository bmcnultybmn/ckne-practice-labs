mode=write
prepare(){
cat <<'YAML' | k apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: public
  namespace: ckne-course
spec:
  gatewayClassName: cilium
  listeners:
  - name: http
    protocol: HTTP
    port: 80
YAML
}
evaluate(){
  criterion 'Path' 'eq "$(k get httproute web-route -o jsonpath='\''{.spec.rules[0].matches[0].path.value}'\'')" /index.html'
  criterion 'Accepted' 'route_accepted web-route'
  criterion 'Matching path' 'http_is allowed http://cilium-gateway-public/index.html 200'
  criterion 'Root no route' 'http_is allowed http://cilium-gateway-public/ 404'
}
