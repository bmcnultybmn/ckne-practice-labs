mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Destination flow' 'generate allowed; observe --to-pod "ckne-course/$(pod_name web)" | grep -F "$(pod_name web)" >/dev/null'
  criterion 'Destination' 'expect "$(pod_name web)" "Destination pod"'
}
