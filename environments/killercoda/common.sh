#!/usr/bin/env bash
# Source a profile wrapper in the current shell. This file never installs or
# removes a CNI, changes kubeconfig, edits Helm values, or creates workloads.
kc_fail(){ printf 'BLOCKED — %s\n' "$*" >&2; return 2; }
kc_warn(){ printf 'NOTE — %s\n' "$*" >&2; }
kc_tool(){ command -v "$1" >/dev/null || { kc_fail "Missing tool: $1"; return 2; }; }
kc_get(){ kubectl --request-timeout=15s "$@"; }
kc_crd(){ kc_get get crd "$1" -o name >/dev/null; }
kc_cilium(){
  kc_get -n kube-system get ds cilium || return 2
  kubectl -n kube-system rollout status ds/cilium --timeout=90s || return 2
  kc_get -n kube-system get cm cilium-config -o name || return 2
}
kc_config(){
  kc_get -n kube-system get cm cilium-config -o jsonpath="{.data.$1}"
}
kc_gateway(){
  kc_crd gateways.gateway.networking.k8s.io || { kc_fail "Gateway API CRDs missing; choose another playground."; return 2; }
  kc_crd httproutes.gateway.networking.k8s.io || return 2
  kc_get get gatewayclass cilium || { kc_fail "Cilium GatewayClass missing; no automatic installation."; return 2; }
}
kc_mesh_context(){
  local c=$1
  kubectl --context "$c" --request-timeout=15s get nodes || return 2
  kubectl --context "$c" --request-timeout=15s -n kube-system get ds cilium || return 2
}
kc_setup(){
  local profile=$1 context a b value
  shift
  [[ ${1:-} == --yes ]] || { kc_fail "Use --yes only in the disposable Killercoda playground."; return 2; }
  shift
  printf '\nKillercoda environment: %s\n' "$profile"
  kc_tool git || return 2
  if [[ "$profile" == bare ]]; then
    uname -r
    ip -br addr || return 2
    kc_warn "This is host inspection only. Install Kubernetes/Cilium separately using the playground instructions. Original lab 01 is not portable yet."
    return 0
  fi
  # These playgrounds may be plain Linux hosts without Kubernetes.
  case "$profile" in
    tcpdump) kc_tool tcpdump || return 2; tcpdump --version | head -1; return 0 ;;
    ip-iptables) kc_tool ip || return 2; kc_tool iptables || return 2; ip -br addr; ip route; return 0 ;;
  esac
  kc_tool kubectl || return 2
  kc_tool python3 || return 2
  if [[ "$profile" == clustermesh ]]; then
    kubectl config get-contexts || return 2
    a=${1:-}; b=${2:-}
    if [[ -z "$a" || -z "$b" || "$a" == "$b" ]]; then
      kc_warn "Specify two different context names after --yes. No context switching or ClusterMesh installation is performed."
      return 2
    fi
    kc_mesh_context "$a" || return 2
    kc_mesh_context "$b" || return 2
    kc_warn "Both contexts visible from this terminal. Original lab 15 hardcodes Kind names; use playground exercises until adapted. Separate kubeconfigs/terminals may require manual inspection."
    return 0
  fi
  context=$(kubectl config current-context) || return 2
  printf 'Selected context: %s\n' "$context"
  kc_get get nodes -o wide || return 2
  kubectl wait --for=condition=Ready node --all --timeout=90s || return 2
  case "$profile" in
    dns)
      kc_get -n kube-system get svc kube-dns || return 2
      kc_get -n kube-system get pods -l k8s-app=kube-dns || return 2 ;;
    cilium|cilium-one-node|hubble|gateway|metrics|bgp|egress|multus|inference|wireguard)
      kc_cilium || return 2 ;;
  esac
  case "$profile" in
    cilium|cilium-one-node)
      printf 'IPAM: %s\n' "$(kc_config ipam)"
      printf 'kube-proxy replacement: %s\n' "$(kc_config kube-proxy-replacement)"
      command -v helm >/dev/null && helm list -n kube-system || kc_warn "Helm inspection unavailable; F04–F05 may need the Helm playground."
      kc_get get gatewayclass 2>/dev/null || kc_warn "Gateway API not available; use gateway profile later."
      ;;
    dns)
      kc_warn "D09 requires policy enforcement; the DNS runner checks baseline DNS/HTTP when each exercise starts."
      ;;
    hubble)
      kubectl -n kube-system exec ds/cilium -c cilium-agent -- hubble status || { kc_fail "Agent-local Hubble status unavailable; use playground Hubble CLI or adapt checks."; return 2; }
      kc_get -n kube-system get deploy hubble-relay 2>/dev/null || kc_warn "Relay is not present; local agent observations may still work."
      ;;
    gateway) kc_gateway || return 2 ;;
    metrics)
      value=$(kc_config prometheus-serve-addr) || return 2
      printf 'Cilium prometheus-serve-addr: %s\n' "${value:-unset}"
      [[ -n "$value" ]] || kc_warn "Metrics not confirmed by config; inspect agent port 9962 before F47/E18."
      ;;
    istio-sidecar)
      kc_get -n istio-system get deploy istiod || return 2
      kc_get get ns --show-labels || return 2
      kc_warn "Verify sidecar injection for the exercise namespace. No namespace labels changed by this setup."
      ;;
    istio-ambient)
      kc_get -n istio-system get pods || return 2
      kc_get get pods -A || return 2
      kc_warn "Inspect the playground's ambient mesh. Original lab 19 requires sidecar mode."
      ;;
    jaeger)
      kc_get get pods -A || return 2
      kc_get get svc -A || return 2
      kc_warn "Inspect the supplied tracing components. Original lab 21 requires its own compatible demo/collector."
      ;;
    helm)
      kc_tool helm || return 2
      helm list -n kube-system || return 2
      ;;
    tcpdump) kc_tool tcpdump || return 2; tcpdump --version | head -1 ;;
    ip-iptables)
      kc_tool ip || return 2
      kc_tool iptables || return 2
      ip -br addr; ip route
      ;;
    bgp)
      kc_crd ciliumbgpclusterconfigs.cilium.io || return 2
      kc_crd ciliumbgppeerconfigs.cilium.io || return 2
      kc_crd ciliumbgpadvertisements.cilium.io || return 2
      kc_warn "BGP CRDs alone do not establish a functioning BGP control plane or external router."
      ;;
    egress)
      kc_crd ciliumegressgatewaypolicies.cilium.io || return 2
      printf 'Egress gateway setting: %s\n' "$(kc_config enable-egress-gateway)"
      kc_warn "Original lab 14 requires an external target and feature configuration."
      ;;
    multus)
      kc_crd network-attachment-definitions.k8s.cni.cncf.io || { kc_fail "Multus CRD missing; original lab 05 needs a separate Multus installation."; return 2; }
      kc_get get ds -A | grep -i multus || { kc_fail "Multus DaemonSet not found."; return 2; }
      ;;
    inference)
      kc_gateway || return 2
      kc_crd inferencepools.inference.networking.k8s.io || { kc_fail "InferencePool CRD missing; original lab 12 needs additional components."; return 2; }
      kc_warn "Verify a compatible inference controller and endpoint picker; CRDs alone are insufficient."
      ;;
    wireguard)
      printf 'WireGuard setting: %s\n' "$(kc_config enable-wireguard)"
      kc_warn "Original lab 17 modifies cluster-wide encryption; this profile does not enable it."
      ;;
    *) kc_fail "Unknown profile: $profile"; return 2 ;;
  esac
  # Only bind the Cilium coursework context after validation. This stays in the
  # user's current shell if the profile wrapper was sourced.
  case "$profile" in
    cilium|cilium-one-node|hubble|gateway|metrics|bgp|egress|multus|inference|wireguard)
      export CKNE_COURSE_CONTEXT="$context" ;;
  esac
  printf 'Environment inspection complete. No cluster configuration changed.\n'
  if [[ "$profile" == dns ]]; then
    printf 'Next: ./coursework/dns/lab.sh start D01 --yes\n'
  elif [[ "$profile" == cilium || "$profile" == cilium-one-node ]]; then
    printf 'Next: ./coursework/cilium/lab.sh start F01 --yes (or your current question)\n'
  fi
  return 0
}
