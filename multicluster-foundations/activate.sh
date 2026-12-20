#!/usr/bin/env bash
# Source this file in a dedicated lab shell.
export MC_STATE="${MC_STATE:-$HOME/.cache/ckne-multicluster}"
if [[ ! -r "$MC_STATE/contexts.env" || ! -r "$MC_STATE/kubeconfig" ]]; then
  echo "Run bootstrap.sh first." >&2
  return 1 2>/dev/null || exit 1
fi
source "$MC_STATE/contexts.env"
export KUBECONFIG="$MC_STATE/kubeconfig"
echo "Practice kubeconfig active. A=$A; B=$B"
