mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Cilium policy exists' 'k get cnp web-access >/dev/null'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
