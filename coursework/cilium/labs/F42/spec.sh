mode=read
prepare(){
  :
}
evaluate(){
  criterion 'GatewayClass' 'expect "$(kubectl get gatewayclass cilium -o jsonpath='\''{.metadata.name}'\'')" "GatewayClass"'
}
