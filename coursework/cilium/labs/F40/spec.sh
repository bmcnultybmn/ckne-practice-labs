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
  criterion 'Blocked request' 'blocked denied http://web'
  criterion 'Drop observed' 'generate denied; observe_from denied --from-pod ckne-course/denied --verdict DROPPED | grep -Ei '\''DROPPED|Policy denied'\'' >/dev/null'
}
