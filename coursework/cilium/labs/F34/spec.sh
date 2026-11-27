mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Policy exists' 'k get cnp client-egress >/dev/null'
  criterion 'DNS resolves' 'dns_resolves allowed'
  criterion 'HTTP blocked' 'blocked allowed http://web'
}
