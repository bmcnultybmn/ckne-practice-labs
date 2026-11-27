mode=read
prepare(){
  :
}
evaluate(){
  criterion 'HTTP status' 'expect "$(status allowed http://web)" "HTTP status"'
}
