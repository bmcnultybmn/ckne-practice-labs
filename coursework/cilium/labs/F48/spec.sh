mode=read
prepare(){
  :
}
evaluate(){
  criterion 'WireGuard setting' 'expect "$(v=$(kubectl -n kube-system get cm cilium-config -o jsonpath='\''{.data.enable-wireguard}'\''); echo "${v:-unset}")" "WireGuard setting"'
}
