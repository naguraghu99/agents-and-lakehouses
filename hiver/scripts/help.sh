#!/usr/bin/env bash
set -euo pipefail

cat <<'EOF'
Hiver build — available scripts (run from hiver/)

  ./scripts/setup.sh     create .venv and install pinned deps (uv sync)
  ./scripts/check.sh     lint + byte-compile (same checks as CI)
  ./scripts/up.sh        start RustFS + Iceberg REST + Spark
  ./scripts/down.sh      stop the stack (keeps data volumes)
  ./scripts/ps.sh        show stack status
  ./scripts/logs.sh      follow Spark logs (or: ./scripts/logs.sh <service>)
  ./scripts/data.sh      print how to get twcs.csv (never committed)
  ./scripts/pipeline.sh  Phase 2: bronze -> silver -> gold (not built yet)
  ./scripts/eval.sh      Phase 4: reproduce headline numbers (not built yet)
  ./scripts/repro.sh     clean-clone check: setup + eval under 15 minutes

Scripts are bash — Linux/macOS, or WSL on Windows.
EOF
