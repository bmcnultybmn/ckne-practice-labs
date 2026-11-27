mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Endpoint security identity' 'expect "$(k get ciliumendpoint allowed -o jsonpath='\''{.status.identity.id}'\'')" "Endpoint security identity"'
}
