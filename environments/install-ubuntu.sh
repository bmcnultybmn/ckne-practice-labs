#!/usr/bin/env bash
# Run only on a disposable Ubuntu VM, not a managed Kubernetes playground.
set -euo pipefail
if [[ $EUID -ne 0 ]]; then exec sudo bash "$0" "$@"; fi
apt-get update
apt-get install -y docker.io curl ca-certificates python3 git iproute2 tcpdump openssl
systemctl enable --now docker
arch=$(dpkg --print-architecture)
case "$arch" in amd64|arm64) ;; *) echo 'Unsupported architecture'; exit 2;; esac
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT; cd "$tmp"
# Download upstream release assets; verify available SHA256 checksums before installation.
KIND_VERSION=${KIND_VERSION:-v0.30.0}; KUBECTL_VERSION=${KUBECTL_VERSION:-v1.34.0}; HELM_VERSION=${HELM_VERSION:-v3.19.0}
if ! command -v kind >/dev/null; then curl -fL "https://kind.sigs.k8s.io/dl/$KIND_VERSION/kind-linux-$arch" -o kind; install -m 0755 kind /usr/local/bin/kind; fi
if ! command -v kubectl >/dev/null; then
  curl -fLO "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/$arch/kubectl"; curl -fLO "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/$arch/kubectl.sha256"
  echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check; install -m 0755 kubectl /usr/local/bin/kubectl
fi
if ! command -v helm >/dev/null; then
  f="helm-$HELM_VERSION-linux-$arch.tar.gz"; curl -fLO "https://get.helm.sh/$f"; curl -fLO "https://get.helm.sh/$f.sha256sum"; sha256sum --check "$f.sha256sum"; tar -xzf "$f"; install -m 0755 "linux-$arch/helm" /usr/local/bin/helm
fi
if ! command -v cilium >/dev/null; then
  v=$(curl -fsSL https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt); f="cilium-linux-$arch.tar.gz"; curl -fLO "https://github.com/cilium/cilium-cli/releases/download/$v/$f"; curl -fLO "https://github.com/cilium/cilium-cli/releases/download/$v/$f.sha256sum"; sha256sum --check "$f.sha256sum"; tar -xzf "$f"; install -m 0755 cilium /usr/local/bin/cilium
fi
printf '\nInstalled. Use a root shell on the disposable VM, or configure Docker access yourself.\n'
