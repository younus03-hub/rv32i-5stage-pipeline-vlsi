#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
verilator --lint-only -Wall -Wno-fatal -Irtl rtl/*.sv
echo "Verilator lint completed."
