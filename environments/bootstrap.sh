#!/usr/bin/env bash
set -euo pipefail
profile=${1:?profile}; cd "$(dirname "$0")"
source versions.env
if [[ $profile == standard ]]; then kubectl get nodes; kubectl wait --for=condition=Ready node --all --timeout=120s; exit; fi
if [[ $profile == istio ]]; then
  # Use dedicated existing Istio playground; avoid altering a Cilium environment.
  kubectl get ns istio-system; kubectl -n istio-system get pods; exit
fi
for c in docker kind kubectl helm; do command -v "$c" >/dev/null || { echo "Install $c first; see environments/README.md"; exit 2; }; done
docker info >/dev/null
create(){ local name=$1 pod=$2 svc=$3 mode=$4; if kind get clusters | grep -Fxq "$name"; then echo "Reusing $name"; return; fi
  cat <<YAML | kind create cluster --name "$name" --image "$KIND_NODE_IMAGE" --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
networking:
  disableDefaultCNI: true
  kubeProxyMode: "$mode"
  podSubnet: "$pod"
  serviceSubnet: "$svc"
nodes:
- role: control-plane
- role: worker
- role: worker
YAML
}
# Test and mount BPFFS inside each dedicated Kind node before Helm.
# Do not bypass a provider's kernel/security restrictions.
prepare_bpffs(){
  local name=$1 nodes node
  nodes=$(kind get nodes --name "$name")
  [[ -n "$nodes" ]] || { echo "BLOCKED: no nodes found for $name" >&2; return 2; }
  while IFS= read -r node; do
    echo "Checking BPF filesystem on $node..."
    if ! docker exec "$node" sh -ec '
      if [ "$(findmnt -n -o FSTYPE --mountpoint /sys/fs/bpf)" != bpf ]; then
        mount -t bpf bpf /sys/fs/bpf
      fi
      test "$(findmnt -n -o FSTYPE --mountpoint /sys/fs/bpf)" = bpf
    '; then
      echo "BLOCKED: $node cannot mount /sys/fs/bpf." >&2
      echo "Cilium cannot start without BPFFS. Use a full disposable VM or a preconfigured Cilium playground." >&2
      echo "No Helm installation attempted by this run; the Kind cluster is retained for diagnosis." >&2
      return 2
    fi
    echo "OK: $node BPFFS mounted"
  done <<< "$nodes"
}
install_cilium(){ local name=$1; shift; prepare_bpffs "$name"; helm repo add cilium https://helm.cilium.io/ --force-update; helm repo update cilium; helm upgrade --install cilium cilium/cilium --version "$CILIUM_VERSION" --kube-context "kind-$name" -n kube-system --set bpf.autoMount.enabled=false --set kubeProxyReplacement=true --set k8sServiceHost="$name-control-plane" --set k8sServicePort=6443 --set ipam.mode=kubernetes --set operator.replicas=1 --set hubble.relay.enabled=true --set prometheus.enabled=true --set gatewayAPI.enabled=true "$@" --wait --timeout 8m || { echo "Cilium installation did not become ready; inspecting pods and events." >&2; kubectl --context "kind-$name" -n kube-system get pods -o wide >&2 || true; kubectl --context "kind-$name" -n kube-system get events --sort-by=.lastTimestamp | tail -20 >&2 || true; return 1; }; kubectl --context "kind-$name" wait --for=condition=Ready node --all --timeout=180s; }
gateway(){ kubectl --context "$1" apply -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$GATEWAY_VERSION/standard-install.yaml"; }
if [[ $profile == bare ]]; then create ckne-bare 10.244.0.0/16 10.96.0.0/16 iptables; kubectl config use-context kind-ckne-bare; exit; fi
if [[ $profile == multicluster ]]; then
  for i in 1 2; do create "ckne-mesh$i" "10.$((20+i)).0.0/16" "10.$((30+i)).0.0/16" none; gateway "kind-ckne-mesh$i"; install_cilium "ckne-mesh$i" --set cluster.name="ckne-mesh$i" --set cluster.id="$i"; done
  kubectl config use-context kind-ckne-mesh1; echo 'Two clusters ready; use cilium CLI to connect them in lab 15.'; exit
fi
name=ckne-$profile
create "$name" 10.244.0.0/16 10.96.0.0/16 none; kubectl config use-context "kind-$name"; gateway "kind-$name"
args=()
if [[ $profile == bgp ]]; then args+=(--set bgpControlPlane.enabled=true); fi
if [[ $profile == cilium ]]; then args+=(--set egressGateway.enabled=true --set bpf.masquerade=true); fi
install_cilium "$name" "${args[@]}"
if [[ $profile == multus ]]; then kubectl apply -f "https://raw.githubusercontent.com/k8snetworkplumbingwg/multus-cni/$MULTUS_VERSION/deployments/multus-daemonset-thick.yml"; fi
if [[ $profile == bgp ]]; then echo 'BGP control plane ready; external FRR peer must be installed using lab 13 instructions.'; fi
if [[ $profile == inference ]]; then echo 'Base Cilium cluster ready, but Cilium Gateway support alone does not implement the inference endpoint picker. Use a compatible inference controller; see lab 12.'; fi
