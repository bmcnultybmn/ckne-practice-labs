#!/usr/bin/env bash
# Run only in a fresh, disposable Killercoda CKNE Playground ClusterMesh.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
[[ ${1:-} == --yes && ( $# == 1 || $# == 3 ) ]] || {
  echo "Usage: bash setup-killercoda.sh --yes [CONTEXT_A CONTEXT_B]"
  exit 2
}
command -v kubectl >/dev/null || { echo "BLOCKED: kubectl missing. Open CKNE Playground ClusterMesh."; exit 1; }
state="${MC_STATE:-$HOME/.cache/ckne-multicluster}"
if [[ -f "$state/contexts.env" && -f "$state/kubeconfig" ]]; then
  source ./activate.sh
  [[ $MC_MODE == adopt ]] || { echo "Existing state is not an adopted playground. Use a fresh session or distinct absolute MC_STATE."; exit 1; }
  if [[ $# == 3 && ( "$2" != "$A" || "$3" != "$B" ) ]]; then
    echo "Existing state uses a different context pair."; exit 1
  fi
else
  kubectl config get-contexts
  if [[ $# == 3 ]]; then
    a=$2; b=$3
  else
    names=$(kubectl config get-contexts -o name)
    mapfile -t contexts < <(printf '%s\n' "$names" | sed '/^$/d')
    if [[ ${#contexts[@]} != 2 ]]; then
      echo "BLOCKED: expected two contexts in this terminal."
      echo "Read the provider's instructions to locate both kubeconfigs. If there are extra contexts, explicitly select the two disposable contexts:"
      echo '  bash setup-killercoda.sh --yes "ACTUAL_A" "ACTUAL_B"'
      exit 1
    fi
    a=${contexts[0]}; b=${contexts[1]}
  fi
  [[ $a != "$b" ]] || { echo "BLOCKED: choose two different contexts."; exit 1; }
  for c in "$a" "$b"; do
    echo "=== Checking $c ==="
    kubectl --context "$c" --request-timeout=15s get nodes -o wide
    can=$(kubectl --context "$c" --request-timeout=15s auth can-i create namespaces)
    [[ $can == yes ]] || { echo "BLOCKED: cannot create a lab namespace in $c."; exit 1; }
  done
  bash bootstrap.sh adopt "$a" "$b" --yes
  source ./activate.sh
fi
# Check the isolated config rather than assuming original names are cluster entries.
for side in A B; do
  c=${!side}
  echo "=== Cluster $side: $c ==="
  kubectl --context "$c" --request-timeout=15s get nodes -o wide
  uid=$(kubectl --context "$c" --request-timeout=15s get ns kube-system -o jsonpath='{.metadata.uid}')
  expected=MC_UID_$side
  [[ $uid == "${!expected}" ]] || { echo "BLOCKED: cluster identity changed."; exit 1; }
done
echo "Ready. Paste:"
echo 'source ./activate.sh'
echo 'bash lab.sh setup 01'
echo 'bash lab.sh question 01'
