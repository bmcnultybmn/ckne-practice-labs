mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Backend IP' 'expect "$(k get endpointslice -l kubernetes.io/service-name=web -o jsonpath='\''{.items[0].endpoints[0].addresses[0]}'\'')" "Backend IP"'
}
