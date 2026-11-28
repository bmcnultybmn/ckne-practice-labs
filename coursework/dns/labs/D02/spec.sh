prepare(){
:
}
evaluate(){
  criterion 'Short name resolves to Service IP' 'resolves web "$(svc_ip web)"'
  criterion 'FQDN resolves to same IP' 'resolves "web.ckne-dns.svc.$domain." "$(svc_ip web)"'
  criterion 'Answer matches DNS' 'expect "$(svc_ip web)" "Resolved IPv4 address"'
}
