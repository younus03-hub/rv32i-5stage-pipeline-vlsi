#!/usr/bin/env bash
# Confirms the Python reference model agrees with every hand-derived .exp file.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
fail=0
for exp in sim/exp/*.exp; do
  n=$(basename "$exp" .exp)
  case "$n" in
    smoke) hex=sim/program.hex;; branch) hex=sim/program_branch.hex;;
    load) hex=sim/program_load.hex;; lui) hex=sim/program_lui.hex;;
    *) hex=sim/$n.hex;;
  esac
  printf '%-22s ' "$n"
  python3 scripts/rv32i_ref.py "$hex" --exp "$exp" || fail=1
done
exit $fail
