mode=write
prepare(){
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"wrong"}}}'
}
evaluate(){
  criterion 'Correct selector' 'eq "$(k get svc web -o jsonpath='\''{.spec.selector.app}'\'')" web'
  criterion 'HTTP works' 'http_is allowed http://web 200'
}
