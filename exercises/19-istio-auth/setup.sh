#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
need_crd peerauthentications.security.istio.io; ensure_ns; kubectl label ns "$ns" istio-injection=enabled --overwrite
web; k expose deployment web --port=80
for name in allowed denied; do k create sa "$name"; k run "$name" --image=curlimages/curl:8.12.1 --restart=Never --overrides="{\"spec\":{\"serviceAccountName\":\"$name\"}}" --command -- sleep 36000; k wait --for=condition=Ready pod/"$name" --timeout=180s; done
