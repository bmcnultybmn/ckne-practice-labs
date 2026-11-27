mode=read
prepare(){
  :
}
evaluate(){
  criterion 'FQDN schema available' 'kubectl explain ciliumnetworkpolicy.spec.egress.toFQDNs >/dev/null'
  criterion 'Field name' 'expect toFQDNs "FQDN field"'
}
