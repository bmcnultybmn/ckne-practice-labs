mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Chart version' 'expect "$(helm list -n kube-system -o json | python3 -c '\''import json,sys; print(next(x["chart"].removeprefix("cilium-") for x in json.load(sys.stdin) if x["name"]=="cilium"))'\'')" "Chart version"'
}
