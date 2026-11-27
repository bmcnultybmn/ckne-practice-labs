mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Gateway class and listener' 'eq "$(k get gateway public -o jsonpath='\''{.spec.gatewayClassName}:{.spec.listeners[0].protocol}:{.spec.listeners[0].port}'\'')" cilium:HTTP:80'
  criterion 'HTTPRoute accepted' 'route_accepted web-route'
  criterion 'Gateway serves HTTP' 'http_is allowed http://cilium-gateway-public 200'
}
