#!/bin/bash
set -euo pipefail

# UID is readonly in bash, so the compose user is passed as HOST_UID/HOST_GID
export HOST_UID=$(id -u)
export HOST_GID=$(id -g)

cd "$(dirname "${BASH_SOURCE[0]}")"
docker compose --env-file pins.env run --rm benchmark "$@"
