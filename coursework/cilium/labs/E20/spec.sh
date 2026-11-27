mode=write
prepare(){
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"wrong"},"ports":[{"port":80,"targetPort":81}]}}'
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
  criterion 'Service' 'eq "$(k get svc web -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:80:80:web'
  criterion 'Ready endpoints' 'ready_eps web'
  criterion 'Policy' 'k get cnp web-access >/dev/null'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
