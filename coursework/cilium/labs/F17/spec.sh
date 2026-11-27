mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Service frontend present' 'agent allowed cilium-dbg service list | grep -F "$(k get svc web -o jsonpath='\''{.spec.clusterIP}'\''):80" >/dev/null'
  criterion 'Frontend IP' 'expect "$(k get svc web -o jsonpath='\''{.spec.clusterIP}'\'')" "Frontend IP"'
}
