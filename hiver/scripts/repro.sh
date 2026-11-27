#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

# The clean-clone check: does a fresh checkout reproduce the headline numbers?
require_file "$HIVER_DIR/eval/run.py" "Phase 4 creates eval/run.py."

"$HIVER_DIR/scripts/setup.sh"
"$HIVER_DIR/scripts/eval.sh"
