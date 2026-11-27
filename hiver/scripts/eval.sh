#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

require_file "$HIVER_DIR/eval/run.py" "Phase 4 creates eval/run.py."
require_cmd uv "Install it: https://docs.astral.sh/uv/"

cd "$HIVER_DIR"
uv run python eval/run.py
