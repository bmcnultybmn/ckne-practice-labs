mode=write
prepare(){
  :
}
evaluate(){
  criterion 'Raw Cilium metrics' 'grep '\''^# HELP cilium_'\'' "$work/metrics.txt" >/dev/null'
  criterion 'Counter exists' 'saved_counter'
}
