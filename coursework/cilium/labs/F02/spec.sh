mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Ready agent count' 'expect "$(kubectl -n kube-system get ds cilium -o jsonpath='\''{.status.numberReady}'\'')" "Ready agent count"'
}
