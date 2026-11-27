mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Source flow' 'generate allowed; observe --from-pod ckne-course/allowed | grep -Ei "ckne-course/allowed" >/dev/null'
  criterion 'Source' 'expect allowed "Source pod"'
}
