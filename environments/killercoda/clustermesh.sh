#!/usr/bin/env bash
# Source from repository root: source environments/killercoda/clustermesh.sh --yes
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  printf 'Source this file so the selected context stays available:\n  source environments/killercoda/clustermesh.sh --yes%s\n' ' CONTEXT1 CONTEXT2'
  exit 2
fi
source "$(dirname "${BASH_SOURCE[0]}")/common.sh" || return 2
kc_setup clustermesh "$@"
