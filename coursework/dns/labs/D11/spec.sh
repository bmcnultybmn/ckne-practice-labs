prepare(){
custom_dns broken
}
evaluate(){
  criterion 'Custom resolver retained' 'k get deploy custom-dns >/dev/null && k get cm custom-dns >/dev/null'
  criterion 'Custom resolver forwards Service DNS' 'custom_resolves "web.ckne-dns.svc.$domain." "$(svc_ip web)"'
  criterion 'Default DNS still healthy' 'dns_ok'
}
