mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Policy' 'k get cnp web-access >/dev/null'
  criterion 'Path permitted' 'http_is allowed http://web/index.html 200'
  criterion 'Root denied' 'http_is allowed http://web/ 403'
  criterion 'Other client blocked' 'blocked denied http://web'
}
