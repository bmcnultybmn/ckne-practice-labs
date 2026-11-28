prepare(){
cat <<'YAML' | k apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: client-egress
  namespace: ckne-dns
spec:
  podSelector:
    matchLabels:
      role: client
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: web
    ports:
    - protocol: TCP
      port: 80
YAML
}
evaluate(){
  criterion 'Policy retained' 'k get networkpolicy client-egress >/dev/null'
  criterion 'UDP DNS resolves' 'dns_ok'
  criterion 'TCP DNS resolves' 'dig_client +tcp +search +short web A | grep -Fx "$(svc_ip web)" >/dev/null'
  criterion 'HTTP works' 'http_ok'
}
