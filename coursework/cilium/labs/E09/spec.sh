mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Policy' 'k get cnp client-egress >/dev/null'
  criterion 'DNS resolves' 'dns_resolves allowed'
  criterion 'HTTP blocked' 'blocked allowed http://web'
  criterion 'Other client still works' 'http_is denied http://web 200'
}
