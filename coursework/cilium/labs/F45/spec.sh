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
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: web-route
  namespace: ckne-course
spec:
  parentRefs:
  - name: public
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: web
      port: 81
YAML
}
evaluate(){
  criterion 'Backend port' 'eq "$(k get httproute web-route -o jsonpath='\''{.spec.rules[0].backendRefs[0].port}'\'')" 80'
  criterion 'Gateway class and listener' 'eq "$(k get gateway public -o jsonpath='\''{.spec.gatewayClassName}:{.spec.listeners[0].protocol}:{.spec.listeners[0].port}'\'')" cilium:HTTP:80'
  criterion 'HTTPRoute accepted' 'route_accepted web-route'
  criterion 'Gateway serves HTTP' 'http_is allowed http://cilium-gateway-public 200'
}
