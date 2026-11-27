#!/usr/bin/env bash
set -euo pipefail

cat <<'EOF'
The Hiver dataset is not in this repo.

  1. Download thoughtvector/customer-support-on-twitter from Kaggle.
  2. Unzip it and keep twcs.csv OUTSIDE this repo (e.g. ~/data/twcs.csv).
  3. Work from a 1% subsample only (Phase 1) — never load all ~3M rows locally.

Details: ../SETUP.md ("Secrets, data, and credentials").
EOF
