mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Hubble status succeeds' 'agent allowed hubble status >/dev/null'
  criterion 'Healthcheck value' 'expect "$(agent allowed hubble status | awk '\''tolower($1) ~ /^healthcheck/ {print $NF; exit}'\'')" "Hubble healthcheck"'
}
