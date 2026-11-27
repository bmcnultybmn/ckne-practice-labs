#!/usr/bin/env bash
set -euo pipefail
source "$LAB_ROOT/common.sh"
openssl req -x509 -nodes -newkey rsa:2048 -days 2 -subj /CN=web.ckne.test -addext subjectAltName=DNS:web.ckne.test -keyout tls.key -out tls.crt
k create secret tls web-tls --cert=tls.crt --key=tls.key
k apply -f gateway.yaml
