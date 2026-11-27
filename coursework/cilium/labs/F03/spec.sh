mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Operator deployment' 'expect "$(kubectl -n kube-system get deploy cilium-operator -o jsonpath='\''{.metadata.name}'\'')" "Operator deployment"'
}
