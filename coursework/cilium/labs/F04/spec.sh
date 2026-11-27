mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Helm release' 'expect "$(helm list -n kube-system -o json | python3 -c '\''import json,sys; print(next(x["name"] for x in json.load(sys.stdin) if x["name"]=="cilium"))'\'')" "Helm release"'
}
