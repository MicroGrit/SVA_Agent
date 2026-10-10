#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT_DIR/reports"
python3 "$ROOT_DIR/scripts/scan_synopsys_sva.py" --output "$ROOT_DIR/reports"
