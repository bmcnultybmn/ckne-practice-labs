#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker info >/dev/null
docker pull nginx:alpine
docker pull busybox:1.36
for c in ckne-docker-web ckne-docker-client ckne-docker-broken ckne-docker-temp ckne-docker-build ckne-docker-peer; do
 if docker container inspect "$c" >/dev/null 2>&1; then echo "Existing lab container $c; use a fresh playground or clean it up first."; exit 1; fi
done
mkdir -p site
printf 'CKNE docker lab\n' > site/index.html
cat > Dockerfile <<'EOF'
FROM nginx:alpine
COPY site/index.html /usr/share/nginx/html/index.html
EOF
docker run -d --name ckne-docker-broken busybox:1.36 sh -c 'echo "missing configuration"; exit 42'
echo 'Ready. Open QUESTION.md on GitHub.'
