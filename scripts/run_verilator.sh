#!/usr/bin/env bash
# Lint the synthesizable core only (the simulation memory model is excluded).
# Any warning not waived in rtl/rv32i_lint.vlt fails the script.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
CORE=$(ls rtl/*.sv | grep -v rv32i_mem_model.sv)
verilator --lint-only -Wall --top-module rv32i_core rtl/rv32i_lint.vlt $CORE
echo "Verilator lint: clean (core only; waivers are in rtl/rv32i_lint.vlt)"
