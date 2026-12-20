#!/usr/bin/env bash
set -euo pipefail
umask 077
state="${MC_STATE:-$HOME/.cache/ckne-multicluster}"
mkdir -p "$state"
chmod 700 "$state"
command -v kubectl >/dev/null || { echo "Install kubectl first."; exit 1; }
if [[ -f "$state/contexts.env" || -f "$state/kubeconfig" ]]; then
  echo "State already exists at $state. Source activate.sh to reuse it."; exit 1
fi
tmp=$(mktemp -d "$state/bootstrap.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
mode=${1:-}
case "$mode" in
  kind)
    [[ ${2:-} == --yes && $# == 2 ]] || { echo "Usage: bash bootstrap.sh kind --yes"; exit 1; }
    command -v docker >/dev/null && command -v kind >/dev/null || { echo "Install Docker and kind first."; exit 1; }
    docker info >/dev/null
    existing=$(kind get clusters)
    for name in ckne-found-east ckne-found-west; do
      if grep -Fxq "$name" <<< "$existing"; then
        echo "Cluster $name already exists. Do not overwrite it; adopt it explicitly or delete it if disposable."
        exit 1
      fi
    done
    for side in east west; do
      if [[ $side == east ]]; then pod=10.210.0.0/16; svc=10.110.0.0/16; else pod=10.220.0.0/16; svc=10.120.0.0/16; fi
      cat > "$tmp/$side.yaml" <<YAML
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
networking:
  podSubnet: "$pod"
  serviceSubnet: "$svc"
nodes:
- role: control-plane
YAML
      kind create cluster --name "ckne-found-$side" --config "$tmp/$side.yaml" --kubeconfig "$tmp/$side.kubeconfig" --wait 120s
    done
    a=kind-ckne-found-east
    b=kind-ckne-found-west
    ;;
  adopt)
    [[ $# == 4 && $4 == --yes ]] || { echo "Usage: bash bootstrap.sh adopt CONTEXT_A CONTEXT_B --yes"; exit 1; }
    a=$2; b=$3
    [[ $a != "$b" ]] || { echo "Choose two distinct contexts."; exit 1; }
    # Copy only the two explicitly selected configurations; original kubeconfig is untouched.
    expected_a=$(kubectl --context "$a" get ns kube-system -o jsonpath='{.metadata.uid}')
    expected_b=$(kubectl --context "$b" get ns kube-system -o jsonpath='{.metadata.uid}')
    [[ -n $expected_a && -n $expected_b && $expected_a != "$expected_b" ]] || { echo "Select two distinct disposable clusters."; exit 1; }
    kubectl --context "$a" config view --minify --flatten --raw > "$tmp/east.kubeconfig"
    kubectl --context "$b" config view --minify --flatten --raw > "$tmp/west.kubeconfig"
    ;;
  *) echo "Use 'kind --yes' for two disposable clusters, or 'adopt CONTEXT_A CONTEXT_B --yes' for existing disposable clusters."; exit 1 ;;
esac
KUBECONFIG="$tmp/east.kubeconfig:$tmp/west.kubeconfig" kubectl config view --flatten --raw > "$tmp/merged"
uid_a=$(kubectl --kubeconfig "$tmp/merged" --context "$a" get ns kube-system -o jsonpath='{.metadata.uid}')
uid_b=$(kubectl --kubeconfig "$tmp/merged" --context "$b" get ns kube-system -o jsonpath='{.metadata.uid}')
[[ -n $uid_a && -n $uid_b && $uid_a != "$uid_b" ]] || { echo "The contexts must connect to different clusters; check for conflicting kubeconfig entry names."; exit 1; }
if [[ $mode == adopt && ( $uid_a != "$expected_a" || $uid_b != "$expected_b" ) ]]; then
  echo "Merged kubeconfig changed a cluster identity. Resolve conflicting entry names first."; exit 1
fi
kubectl --kubeconfig "$tmp/merged" config use-context "$a" >/dev/null
mv "$tmp/merged" "$state/kubeconfig"
printf 'export A=%q\nexport B=%q\nexport MC_MODE=%q\nexport MC_UID_A=%q\nexport MC_UID_B=%q\n' "$a" "$b" "$mode" "$uid_a" "$uid_b" > "$state/contexts.env"
mkdir -p "$state/answers"
echo "Ready. Run: source ./activate.sh"
echo "A=$a, B=$b"
