mode=read
prepare(){
  :
}
evaluate(){
  criterion 'IPAM mode' 'expect "$(kubectl -n kube-system get cm cilium-config -o jsonpath='\''{.data.ipam}'\'')" "IPAM mode"'
}
