#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

require_cmd uv "Install it: https://docs.astral.sh/uv/"
cd "$HIVER_DIR"
uv run ruff check .
uv run python -m compileall -q .
