#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
require_docker
for n in 1 2 3; do name="ch07-web-$n"; if owned "$name"; then docker rm -f "$name"; else echo "Skip $name (absent or not owned by CH07)"; fi; done
echo 'CH07 cleanup complete; images, volumes and other chapters are untouched.'
