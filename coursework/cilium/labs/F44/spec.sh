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
  criterion 'Gateway class and listener' 'eq "$(k get gateway public -o jsonpath='\''{.spec.gatewayClassName}:{.spec.listeners[0].protocol}:{.spec.listeners[0].port}'\'')" cilium:HTTP:80'
  criterion 'HTTPRoute accepted' 'route_accepted web-route'
  criterion 'Gateway serves HTTP' 'http_is allowed http://cilium-gateway-public 200'
}
