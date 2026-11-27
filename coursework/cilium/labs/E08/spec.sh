mode=write
prepare(){
cat <<'YAML' | k apply -f -
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: client-egress
  namespace: ckne-course
spec:
  endpointSelector:
    matchLabels:
      role: allowed
  egress:
  - toEndpoints:
    - matchLabels:
        app: web
    toPorts:
    - ports:
      - port: "80"
        protocol: TCP
YAML
}
evaluate(){
  criterion 'Policy retained' 'k get cnp client-egress >/dev/null'
  criterion 'DNS resolves' 'dns_resolves allowed'
  criterion 'Service HTTP' 'http_is allowed http://web 200'
}
