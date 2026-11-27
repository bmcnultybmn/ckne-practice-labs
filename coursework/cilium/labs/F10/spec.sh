mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Node pod CIDR' 'expect "$(kubectl get node "$(pod_node web)" -o jsonpath='\''{.spec.podCIDR}'\'')" "Node pod CIDR"'
}
