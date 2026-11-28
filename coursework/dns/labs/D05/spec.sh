prepare(){
:
}
evaluate(){
  criterion 'Headless Service configured' 'eq "$(k get svc web-headless -o jsonpath='\''{.spec.clusterIP}'\'')" None'
  criterion 'DNS returns backend pod IP' 'resolves web-headless "$(pod_ip)"'
}
