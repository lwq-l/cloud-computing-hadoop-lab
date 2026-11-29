#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
require_docker; ensure_image
for n in 1 2 3; do ensure_web "$n"; done
echo '=== Three independent Web instances ==='; docker ps --filter "label=$LABEL"
for n in 1 2 3; do http_ok "ch07-web-$n" || { echo "ERROR: HTTP failed on instance $n"; exit 1; }; done
echo 'PASS: three web instances (manual scaling, not Kubernetes)'
