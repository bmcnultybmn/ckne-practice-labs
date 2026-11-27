mode=write
prepare(){
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"wrong"},"ports":[{"port":80,"targetPort":81}]}}'
}
evaluate(){
  criterion 'Service config' 'eq "$(k get svc web -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:80:80:web'
  criterion 'HTTP' 'http_is allowed http://web 200'
  criterion 'Ready endpoints' 'ready_eps web'
}
