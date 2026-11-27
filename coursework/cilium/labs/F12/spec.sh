mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Endpoint name' 'expect "$(k get ciliumendpoint allowed -o jsonpath='\''{.metadata.name}'\'')" "Endpoint name"'
}
