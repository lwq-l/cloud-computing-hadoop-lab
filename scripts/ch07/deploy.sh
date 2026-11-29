#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
require_docker; ensure_image; ensure_web 1
echo '=== Initial instance ==='; docker ps --filter "label=$LABEL"; http_ok ch07-web-1 || { echo 'ERROR: HTTP check failed. nginx:alpine with wget is required; inspect docker logs ch07-web-1.'; exit 1; }; echo 'PASS: initial web service'
