mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Endpoint state' 'expect "$(k get ciliumendpoint allowed -o jsonpath='\''{.status.state}'\'')" "Endpoint state"'
}
