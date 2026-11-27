mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Policy exists' 'k get cnp web-access >/dev/null'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
  criterion 'Labels unchanged' 'eq "$(k get pod allowed -o jsonpath='\''{.metadata.labels.role}'\''):$(k get pod denied -o jsonpath='\''{.metadata.labels.role}'\'')" allowed:denied'
}
