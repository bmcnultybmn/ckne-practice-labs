#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
echo 'Install the inference controller and endpoint picker first using the linked official quickstart.'
k apply -f pool.yaml
# Set gateway parent and endpoint picker reference to your installed controller.
k apply -f route.yaml
