prepare(){
:
}
evaluate(){
  criterion 'CoreDNS Service exists' 'kubectl -n kube-system get svc kube-dns >/dev/null'
  criterion 'UDP query works' 'resolves web "$(svc_ip web)"'
  criterion 'TCP query works' 'dig_client +tcp +search +short web A | grep -Fx "$(svc_ip web)" >/dev/null'
  criterion 'Answer matches DNS Service IP' 'expect "$(kubectl -n kube-system get svc kube-dns -o jsonpath='\''{.spec.clusterIP}'\'')" "kube-dns Service IP"'
}
