mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Cilium namespace' 'expect "$(kubectl -n kube-system get ds cilium -o jsonpath='\''{.metadata.namespace}'\'')" "Cilium namespace"'
}
