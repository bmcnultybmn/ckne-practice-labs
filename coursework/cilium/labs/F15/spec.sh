mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Service IP' 'expect "$(k get svc web -o jsonpath='\''{.spec.clusterIP}'\'')" "Service IP"'
}
