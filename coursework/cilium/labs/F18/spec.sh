mode=read
prepare(){
  :
}
evaluate(){
  criterion 'BPF service entry' 'agent allowed cilium-dbg bpf lb list | grep -F "$(k get svc web -o jsonpath='\''{.spec.clusterIP}'\''):80" >/dev/null'
  criterion 'Service IP' 'expect "$(k get svc web -o jsonpath='\''{.spec.clusterIP}'\'')" "Service IP"'
}
