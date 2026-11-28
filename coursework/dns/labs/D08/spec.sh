prepare(){
break_client_dns
}
evaluate(){
  criterion 'ClusterFirst restored' 'eq "$(k get deploy client -o jsonpath='\''{.spec.template.spec.dnsPolicy}'\'')" ClusterFirst'
  criterion 'Explicit DNS config removed' 'eq "$(k get deploy client -o jsonpath='\''{.spec.template.spec.dnsConfig}'\'')" ""'
  criterion 'DNS works' 'dns_ok'
  criterion 'HTTP works' 'http_ok'
}
