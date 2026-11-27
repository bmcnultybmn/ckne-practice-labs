mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Egress policy exists' 'k get cnp client-egress >/dev/null'
  criterion 'DNS and HTTP work' 'http_is allowed http://web 200'
}
