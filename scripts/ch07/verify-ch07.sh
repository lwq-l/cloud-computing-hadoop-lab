#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
require_docker
pass=0
result(){ if [[ "$1" == true ]]; then echo "PASS: $2"; pass=$((pass+1)); else echo "FAIL: $2"; fi; }
echo '=== CH07 real Docker verification ==='; date -Iseconds
if docker image inspect "$IMAGE" >/dev/null 2>&1; then result true "1/4 image $IMAGE exists"; else result false "1/4 image $IMAGE exists"; fi
running=true; http=true
for n in 1 2 3; do name="ch07-web-$n"; if ! owned "$name" || [[ "$(docker inspect -f '{{.State.Running}} {{.Config.Image}}' "$name" 2>/dev/null || true)" != "true $IMAGE" ]]; then running=false; http=false; fi; done
result "$running" '2/4 three named, labeled, running containers from selected image'
docker ps -a --filter "label=$LABEL" --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
if [[ "$running" == true ]]; then for n in 1 2 3; do name="ch07-web-$n"; if body=$(http_ok "$name"); then echo "HTTP $name: $body"; else http=false; fi; done; fi
result "$http" '3/4 HTTP content verified inside each container'
life=false; name=ch07-web-1
if [[ "$running" == true ]]; then
  if docker stop -t 3 "$name" && [[ "$(docker inspect -f '{{.State.Running}}' "$name")" == false ]]; then
    echo "Stopped: $(docker inspect -f '{{.State.Status}}' "$name")"
    if docker start "$name" && [[ "$(docker inspect -f '{{.State.Running}}' "$name")" == true ]] && http_ok "$name"; then life=true; fi
  fi
fi
result "$life" '4/4 stop/start and post-restart HTTP verified'
echo "RESULT: $pass/4 checks passed; each check worth 5 points, subject to teacher review."
[[ "$pass" == 4 ]]
