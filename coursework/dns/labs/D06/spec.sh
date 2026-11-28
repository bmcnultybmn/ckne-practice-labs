prepare(){
k delete svc web
}
evaluate(){
  criterion 'Service selector and port correct' 'service_ok'
  criterion 'DNS resolves' 'dns_ok'
  criterion 'HTTP works' 'http_ok'
}
