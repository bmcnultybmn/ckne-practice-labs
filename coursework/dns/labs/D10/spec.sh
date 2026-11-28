prepare(){
custom_dns healthy
}
evaluate(){
  criterion 'Alias resolves to web Service IP' 'custom_resolves web.practice.test. "$(svc_ip web)"'
  criterion 'Ordinary DNS forwarded' 'custom_resolves "web.ckne-dns.svc.$domain." "$(svc_ip web)"'
}
