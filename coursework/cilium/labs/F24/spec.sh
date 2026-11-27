mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Policy exists' 'k get networkpolicy web-access >/dev/null'
  criterion 'Allowed' 'http_is allowed http://web 200'
  criterion 'Denied' 'blocked denied http://web'
}
