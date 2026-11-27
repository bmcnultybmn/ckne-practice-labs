mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Replacement setting' 'expect "$(kubectl -n kube-system get cm cilium-config -o jsonpath='\''{.data.kube-proxy-replacement}'\'')" "Replacement setting"'
}
