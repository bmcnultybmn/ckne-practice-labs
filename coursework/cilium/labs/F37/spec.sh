mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Namespace flow' 'generate allowed; observe --namespace ckne-course | grep -Ei "ckne-course/" >/dev/null'
  criterion 'Namespace' 'expect ckne-course "Namespace"'
}
