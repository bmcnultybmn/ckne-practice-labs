mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Web IP' 'expect "$(pod_ip web)" "Web IP"'
  criterion 'Web node' 'expect "$(pod_node web)" "Web node"'
  criterion 'Identity' 'expect "$(k get cep allowed -o jsonpath='\''{.status.identity.id}'\'')" "Identity"'
}
