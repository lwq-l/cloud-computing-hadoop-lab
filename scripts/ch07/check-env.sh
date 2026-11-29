#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
echo '=== CH07 environment check ==='
echo "Project: $ROOT"; uname -r; require_docker; docker version --format 'Client={{.Client.Version}} Server={{.Server.Version}}'; docker image ls; echo "Selected image: $IMAGE"; echo 'PASS: Docker CLI and daemon available (image/service not yet verified)'
