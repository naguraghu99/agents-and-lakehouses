#!/usr/bin/env bash
# Shared helpers for hiver/scripts/*.sh — source this, do not run it directly.
set -euo pipefail

HIVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAKEHOUSE_DIR="$(cd "$HIVER_DIR/../lakehouse" && pwd)"

die() { echo "error: $*" >&2; exit 1; }

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "'$1' not found. $2"
}

require_file() {
  [[ -f "$1" ]] || die "Not built yet: $2"
}
