mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Service config' 'eq "$(k get svc alternate -o jsonpath='\''{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}:{.spec.selector.app}'\'')" ClusterIP:8080:80:web'
  criterion 'Cilium frontend' 'agent allowed cilium-dbg service list | grep -F "$(k get svc alternate -o jsonpath='\''{.spec.clusterIP}'\''):8080" >/dev/null'
  criterion 'HTTP' 'http_is allowed http://alternate:8080 200'
}
