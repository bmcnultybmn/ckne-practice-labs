mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Agent pod name' 'expect "$(agent_name web)" "Agent pod name"'
}
