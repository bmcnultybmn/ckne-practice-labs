mode=write
prepare(){
k patch svc web --type=merge -p '{"spec":{"ports":[{"port":80,"targetPort":81}]}}'
}
evaluate(){
  criterion 'Correct port' 'eq "$(k get svc web -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:80:80:web'
  criterion 'HTTP works' 'http_is allowed http://web 200'
}
