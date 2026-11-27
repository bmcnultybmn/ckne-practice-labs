mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Internal config' 'eq "$(k get svc internal -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:8080:80:web'
  criterion 'NodePort config' 'eq "$(k get svc external -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" NodePort:80:80:web'
  criterion 'NodePort number' 'eq "$(k get svc external -o jsonpath='\''{.spec.ports[0].nodePort}'\'')" 30081'
  criterion 'Internal HTTP' 'http_is allowed http://internal:8080 200'
}
