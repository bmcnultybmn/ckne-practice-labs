mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Web pod IP' 'expect "$(pod_ip web)" "Web pod IP"'
}
