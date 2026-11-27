mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Deny policy exists' 'k get cnp web-deny >/dev/null'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
