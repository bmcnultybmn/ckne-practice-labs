#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")"
web=ckne-docker-web
client=ckne-docker-client
net=ckne-docker-net
running(){ [[ $(docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null) == true ]]; }
attached(){ docker inspect -f '{{json .NetworkSettings.Networks}}' "$1" 2>/dev/null | grep -q "\"$2\""; }
http(){ docker exec "$client" wget -T 5 -qO- "http://$1/" 2>/dev/null; }
has(){ grep -Eq "$2" "$1" 2>/dev/null; }
case "${1:-}" in
1|01) has 01.txt 'ckne-docker-broken';;
2|02) has 02.txt 'nginx[[:space:]]+alpine' && has 02.txt 'busybox[[:space:]]+1\.36';;
3|03) running "$web" && [[ $(docker inspect -f '{{.Config.Image}}' "$web") == nginx:alpine ]] && [[ -z $(docker port "$web") ]];;
4|04) has 04.txt '^ID=alpine';;
5|05) has 05.txt 'missing configuration' && [[ $(cat 05-exit.txt 2>/dev/null) == 42 ]];;
6|06) ip=$(docker inspect -f '{{(index .NetworkSettings.Networks "bridge").IPAddress}}' "$web" 2>/dev/null); [[ -n $ip && $(cat 06.txt 2>/dev/null) == "$ip" ]];;
7|07) has 07.json '"Name": "bridge"' && has 07.json '"Driver": "bridge"';;
8|08) [[ $(docker network inspect -f '{{.Driver}} {{range .IPAM.Config}}{{.Subnet}}{{end}}' "$net" 2>/dev/null) == 'bridge 172.30.50.0/24' ]];;
9|09) running "$web" && attached "$web" "$net" && attached "$web" bridge;;
10) running "$client" && attached "$client" "$net" && [[ $(docker inspect -f '{{.Config.Image}}' "$client") == busybox:1.36 ]];;
11) has 11.html 'Welcome to nginx' && http "$web" | grep -q 'Welcome to nginx';;
12) attached "$web" "$net" && ! attached "$web" bridge && http "$web" | grep -q 'Welcome to nginx';;
13) running "$web" && attached "$web" "$net" && docker port "$web" 80/tcp | grep -q ':18080$' && curl -fsS --max-time 5 http://127.0.0.1:18080/ | grep -q 'Welcome to nginx';;
14) has 14.txt '80/tcp.*:18080';;
15) running ckne-docker-peer && docker inspect -f '{{range .Mounts}}{{if eq .Destination "/usr/share/nginx/html"}}{{.Type}} {{.RW}} {{.Source}}{{end}}{{end}}' ckne-docker-peer | grep -Fxq "bind false $PWD/site" && [[ $(http ckne-docker-peer) == 'CKNE docker lab' ]];;
16) ! docker container inspect ckne-docker-temp >/dev/null 2>&1 && docker volume inspect ckne-docker-data >/dev/null 2>&1 && [[ $(docker run --rm -v ckne-docker-data:/data:ro busybox:1.36 cat /data/proof.txt) == persistent ]];;
17) docker image inspect ckne-docker-site:v1 >/dev/null 2>&1;;
18) running ckne-docker-build && [[ $(docker inspect -f '{{.Config.Image}} {{len .Mounts}}' ckne-docker-build) == 'ckne-docker-site:v1 0' ]] && [[ $(http ckne-docker-build) == 'CKNE docker lab' ]];;
19) has 19-top.txt 'nginx' && has 19-stats.txt 'ckne-docker-web';;
20) ok=0; for c in "$web" "$client" ckne-docker-broken ckne-docker-temp ckne-docker-build ckne-docker-peer; do if docker container inspect "$c" >/dev/null 2>&1; then ok=1; fi; done; [[ $ok == 0 ]] && ! docker network inspect "$net" >/dev/null 2>&1 && ! docker volume inspect ckne-docker-data >/dev/null 2>&1 && docker image inspect ckne-docker-site:v1 >/dev/null 2>&1;;
*) echo 'Usage: bash check.sh 01 ... 20'; exit 2;;
esac
result=$?
if [[ $result == 0 ]]; then echo "PASS: exercise $1"; else echo "FAIL: exercise $1 — review the exact requirements"; fi
exit "$result"
