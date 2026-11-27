#!/usr/bin/env bash
set -u
for cmd in python3 kubectl docker kind helm cilium curl ip tcpdump; do
  if command -v "$cmd" >/dev/null; then printf 'OK      %s\n' "$cmd"; else printf 'MISSING %s\n' "$cmd"; fi
done
uname -r; free -h; df -h /; stat -fc %T /sys/fs/cgroup
kubectl config current-context 2>/dev/null || true
kubectl get nodes -o wide --request-timeout=8s 2>/dev/null || true
docker info --format 'Docker ready: {{.ServerVersion}}' 2>/dev/null || true
