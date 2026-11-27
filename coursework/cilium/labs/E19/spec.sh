mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Endpoint selector' 'eq "$(k get cnp client-egress -o jsonpath='\''{.spec.endpointSelector.matchLabels.role}'\'')" allowed'
  criterion 'DNS match' 'eq "$(k get cnp client-egress -o jsonpath='\''{.spec.egress[0].toPorts[0].rules.dns[0].matchName}'\'')" example.com'
  criterion 'FQDN match' 'eq "$(k get cnp client-egress -o jsonpath='\''{.spec.egress[1].toFQDNs[0].matchName}'\'')" example.com'
}
