#!/usr/bin/env bash
# Source from repository root in an empty disposable Killercoda Cilium playground.
# Unlike cilium.sh, this explicitly changes cluster-wide feature configuration.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  echo "Source this file: source environments/killercoda/cilium-full.sh --yes"
  exit 2
fi
source "$(dirname "${BASH_SOURCE[0]}")/common.sh" || return 2

kc_full_cilium() (
  [[ ${1:-} == --yes ]] || { kc_fail "Use --yes only on an empty disposable Killercoda cluster."; return 2; }
  kc_setup cilium --yes || return 2
  kc_tool helm || return 2
  kc_tool openssl || return 2
  kc_tool curl || return 2

  local release version gateway_version channel crd count=0 all=0 p metrics
  release=$(helm list -n kube-system -o json | python3 -c 'import json,sys; rows=[r for r in json.load(sys.stdin) if r["name"]=="cilium" and r["chart"].startswith("cilium-") and r["status"]=="deployed"]; print(rows[0]["chart"][7:] if len(rows)==1 else "")') || return 2
  version=$release
  [[ $version =~ ^1\.(16|17|18|19|20)\.[0-9]+$ ]] || { kc_fail "Expected deployed Helm release cilium, chart 1.16–1.20; detected: ${version:-none}. Will not reinstall Cilium."; return 2; }
  case "$version" in
    1.16.*) gateway_version=v1.1.0; channel=experimental ;;
    1.17.*) gateway_version=v1.2.0; channel=experimental ;;
    1.18.*) gateway_version=v1.3.0; channel=experimental ;;
    1.19.*) gateway_version=v1.4.1; channel=experimental ;;
    1.20.*) gateway_version=v1.6.1; channel=standard ;;
  esac
  [[ $(kc_config kube-proxy-replacement) == true && $(kc_config enable-l7-proxy) == true ]] || { kc_fail "Gateway requires existing kube-proxy replacement and L7 proxy; choose the Cilium playground."; return 2; }
  echo "Cilium chart $version; Gateway API $gateway_version ($channel)"
  # Do not overwrite pre-existing Gateway API CRDs from another release.
  local crds
  crds=$(kc_get get crd -o name) || return 2
  count=$(grep -c '\.gateway\.networking\.k8s\.io$' <<<"$crds" || true)
  if [[ $count == 0 ]]; then
    kubectl apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$gateway_version/$channel-install.yaml" || return 2
  else
    echo "Gateway CRDs already present; preserving installed versions."
  fi
  for crd in gatewayclasses gateways httproutes referencegrants grpcroutes; do
    kubectl wait --for=condition=Established "crd/$crd.gateway.networking.k8s.io" --timeout=90s || { kc_fail "Missing/incomplete Gateway API CRDs; use a fresh playground."; return 2; }
  done
  # Only change the installed release, never its chart version or CNI mode.
  metrics=$(kc_config prometheus-serve-addr) || return 2
  if [[ $(kc_config enable-hubble) != true || $(kc_config enable-gateway-api) != true || -z $metrics ]] || ! kc_get get gatewayclass cilium >/dev/null 2>&1; then
    helm upgrade cilium cilium --repo https://helm.cilium.io --version "$version" \
      -n kube-system --reuse-values --atomic --timeout 5m \
      --set hubble.enabled=true --set gatewayAPI.enabled=true \
      --set prometheus.enabled=true || { kc_fail "Helm feature update failed; inspect Helm status/logs."; return 2; }
    kubectl -n kube-system rollout restart deployment/cilium-operator || return 2
    kubectl -n kube-system rollout restart ds/cilium || return 2
  fi
  kubectl -n kube-system rollout status deployment/cilium-operator --timeout=180s || return 2
  kubectl -n kube-system rollout status ds/cilium --timeout=180s || return 2
  if kc_get -n kube-system get ds cilium-envoy >/dev/null 2>&1; then
    kubectl -n kube-system rollout status ds/cilium-envoy --timeout=180s || return 2
  fi
  kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=120s || { kc_fail "GatewayClass not accepted; inspect cilium-operator logs."; return 2; }
  kc_get get gatewayclass cilium || return 2
  local pods
  pods=$(kc_get -n kube-system get pods -l k8s-app=cilium -o name) || return 2
  [[ -n $pods ]] || { kc_fail "No Cilium agents."; return 2; }
  while IFS= read -r p; do
    kubectl -n kube-system exec "$p" -c cilium-agent -- hubble status || { kc_fail "Hubble unavailable on $p."; return 2; }
  done <<<"$pods"
  metrics=$(kc_config prometheus-serve-addr) || return 2
  [[ -n $metrics ]] || { kc_fail "Agent metrics address missing."; return 2; }
  echo "Agent metrics address: $metrics"
  # F49 and F50 inspect APIs only: do not activate BGP, egress gateway or encryption.
  kc_crd ciliumegressgatewaypolicies.cilium.io || return 2
  kc_get explain ciliumnetworkpolicy.spec.egress.toFQDNs >/dev/null || return 2
  echo "Full Cilium coursework preflight passed. Gateway external LoadBalancer IP is not required for the in-cluster HTTP checks."
)
if kc_full_cilium "$@"; then
  export CKNE_COURSE_CONTEXT="$(kubectl config current-context)"
  echo "Ready: ./coursework/cilium/lab.sh start F42 --yes (or your current exercise)"
else
  echo "Full setup did not pass; do not start feature-dependent labs." >&2
  return 2
fi
