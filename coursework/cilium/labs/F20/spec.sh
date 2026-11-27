mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Alternate service' 'eq "$(k get svc alternate -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:8080:80:web'
  criterion 'HTTP works' 'http_is allowed http://alternate:8080 200'
}
