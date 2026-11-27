mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Web node' 'expect "$(pod_node web)" "Web node"'
}
