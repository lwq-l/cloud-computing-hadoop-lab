#!/usr/bin/env bash
# Shared functions; this file is sourced by the chapter scripts.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
IMAGE="${CH07_IMAGE:-nginx:alpine}"
LABEL='edu.cloud.ch07=1'
require_docker(){ command -v docker >/dev/null || { echo 'ERROR: Docker CLI not found. 请切换到CNB容器终端。'; exit 1; }; docker info >/dev/null 2>&1 || { echo 'ERROR: Docker daemon unavailable. 请检查CNB运行环境。'; exit 1; }; }
owned(){ [[ "$(docker inspect -f '{{index .Config.Labels "edu.cloud.ch07"}}' "$1" 2>/dev/null || true)" == '1' ]]; }
exists(){ docker container inspect "$1" >/dev/null 2>&1; }
ensure_image(){ if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then echo "Pulling $IMAGE (若失败请联系教师，不要持续重试)"; if command -v timeout >/dev/null; then timeout 120 docker pull "$IMAGE"; else docker pull "$IMAGE"; fi; fi; }
ensure_web(){ local n="$1" name="ch07-web-$1"; if exists "$name"; then owned "$name" || { echo "ERROR: $name exists but is not a chapter-7 container; stop and contact teacher."; exit 1; }; [[ "$(docker inspect -f '{{.Config.Image}}' "$name")" == "$IMAGE" ]] || { echo "ERROR: image changed; run cleanup.sh before redeploying."; exit 1; }; if [[ "$(docker inspect -f '{{.State.Running}}' "$name")" != true ]]; then docker start "$name"; fi; else docker run -d --network none --label "$LABEL" --name "$name" "$IMAGE"; fi; local tmp; tmp=$(mktemp); sed "s/INSTANCE/ch07-web-$n/g" "$ROOT/labs/ch07/index.html" > "$tmp"; chmod 644 "$tmp"; if ! docker cp "$tmp" "$name:/usr/share/nginx/html/index.html"; then rm -f "$tmp"; return 1; fi; rm -f "$tmp"; }
http_body(){ docker exec "$1" sh -c 'wget -q -T 3 -O - http://127.0.0.1:80/' ; }
http_ok(){ local name="$1" result; for attempt in 1 2 3 4 5; do if result=$(http_body "$name" 2>/dev/null) && [[ "$result" == *"$name"* ]]; then printf '%s\n' "$result"; return 0; fi; sleep 1; done; return 1; }
