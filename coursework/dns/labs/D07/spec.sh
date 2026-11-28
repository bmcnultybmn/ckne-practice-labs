prepare(){
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"wrong"}}}'
}
evaluate(){
  criterion 'DNS still resolves' 'dns_ok'
  criterion 'Service selector corrected' 'service_ok'
  criterion 'Ready endpoints' 'ready_eps'
  criterion 'HTTP works' 'http_ok'
}
