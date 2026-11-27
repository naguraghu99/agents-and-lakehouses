#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

require_cmd podman-compose "Install it (SETUP.md Track B), or run 'docker compose logs -f' in lakehouse/."
service="${1:-spark}"
cd "$LAKEHOUSE_DIR"
podman-compose logs -f "$service"
