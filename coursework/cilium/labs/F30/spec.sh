mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Policy exists' 'k get cnp web-access >/dev/null'
  criterion 'GET / allowed' 'http_is allowed http://web/ 200'
  criterion 'Other path denied' 'http_is allowed http://web/index.html 403'
}
