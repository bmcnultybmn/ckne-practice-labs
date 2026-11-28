prepare(){
break_client_dns
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"wrong"},"ports":[{"port":80,"targetPort":81}]}}'
}
evaluate(){
  criterion 'Client DNS policy restored' 'eq "$(k get deploy client -o jsonpath='\''{.spec.template.spec.dnsPolicy}'\'')" ClusterFirst'
  criterion 'No incorrect custom DNS settings' 'eq "$(k get deploy client -o jsonpath='\''{.spec.template.spec.dnsConfig}'\'')" ""'
  criterion 'Service selector and port correct' 'service_ok'
  criterion 'Ready endpoints' 'ready_eps'
  criterion 'Client DNS resolves' 'dns_ok'
  criterion 'Client HTTP works' 'http_ok'
  criterion 'Peer HTTP works' 'k exec peer -- curl -fsS --max-time 6 http://web >/dev/null'
}
