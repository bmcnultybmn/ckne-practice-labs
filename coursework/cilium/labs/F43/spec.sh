mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Gateway configured' 'eq "$(k get gateway public -o jsonpath='\''{.spec.gatewayClassName}:{.spec.listeners[0].protocol}:{.spec.listeners[0].port}'\'')" cilium:HTTP:80'
}
