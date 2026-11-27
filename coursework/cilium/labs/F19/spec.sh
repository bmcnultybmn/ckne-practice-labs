mode=write
prepare(){
k delete svc web
}
evaluate(){
  criterion 'Service configuration' 'eq "$(k get svc web -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:80:80:web'
  criterion 'HTTP works' 'http_is allowed http://web 200'
}
