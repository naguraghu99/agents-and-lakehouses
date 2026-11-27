#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

require_cmd podman-compose "Install it (SETUP.md Track B), or run 'docker compose up -d' in lakehouse/."
cd "$LAKEHOUSE_DIR"
podman-compose up -d
