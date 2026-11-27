mode=read
prepare(){
  :
}
evaluate(){
  criterion 'Egress CRD exists' 'kubectl get crd ciliumegressgatewaypolicies.cilium.io >/dev/null'
  criterion 'CRD name' 'expect ciliumegressgatewaypolicies.cilium.io "Egress gateway CRD"'
}
