#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

require_file "$HIVER_DIR/lakehouse/ingest.py" \
  "Phase 2 creates lakehouse/ingest.py (plus to_silver.py and to_gold.py)."
require_cmd uv "Install it: https://docs.astral.sh/uv/"

cd "$HIVER_DIR"
uv run python lakehouse/ingest.py
uv run python lakehouse/to_silver.py
uv run python lakehouse/to_gold.py
