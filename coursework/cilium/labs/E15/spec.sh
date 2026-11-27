mode=write
prepare(){
  :
}
evaluate(){
  criterion 'TLS Secret' 'eq "$(k get secret web-tls -o jsonpath='\''{.type}'\'')" kubernetes.io/tls'
  criterion 'HTTPS listener' 'eq "$(k get gateway secure -o jsonpath='\''{.spec.listeners[0].protocol}:{.spec.listeners[0].port}:{.spec.listeners[0].tls.certificateRefs[0].name}'\'')" HTTPS:443:web-tls'
  criterion 'Route accepted' 'route_accepted web-route'
  criterion 'HTTPS works' 'tls_http'
}
