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
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
  criterion 'Forwarded evidence' 'grep -Ei '\''ckne-course/allowed.*FORWARDED|FORWARDED.*ckne-course/allowed'\'' "$work/flows.txt" >/dev/null'
  criterion 'Dropped evidence' 'grep -Ei '\''ckne-course/denied.*(DROPPED|Policy denied)|(DROPPED|Policy denied).*ckne-course/denied'\'' "$work/flows.txt" >/dev/null'
}
