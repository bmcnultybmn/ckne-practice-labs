mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Real forwarded flow' 'generate allowed; observe --from-pod ckne-course/allowed --verdict FORWARDED | grep -Ei "FORWARDED" >/dev/null'
  criterion 'Verdict' 'expect FORWARDED "Forwarded verdict"'
}
