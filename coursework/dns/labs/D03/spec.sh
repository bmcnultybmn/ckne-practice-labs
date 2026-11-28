prepare(){
create_remote
}
evaluate(){
  criterion 'Namespace-qualified lookup works' 'resolves remote.ckne-dns-other "$(kubectl -n ckne-dns-other get svc remote -o jsonpath='\''{.spec.clusterIP}'\'')"'
  criterion 'Answer matches remote Service IP' 'expect "$(kubectl -n ckne-dns-other get svc remote -o jsonpath='\''{.spec.clusterIP}'\'')" "Remote Service IP"'
}
