prepare(){
:
}
evaluate(){
  criterion 'Nameserver IP' 'expect "$(resolver_ip)" "First nameserver"'
  criterion 'Search domain' 'expect "$(k exec client -- cat /etc/resolv.conf | awk '\''/^search / {print $2; exit}'\'')" "First search domain"'
}
