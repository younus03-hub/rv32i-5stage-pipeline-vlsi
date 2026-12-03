#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p build out
iverilog -g2012 -s tb_directed -o build/directed.vvp rtl/*.sv tb/tb_directed.sv || exit 1

# name:hex:exp
TESTS="smoke:sim/program.hex:sim/exp/smoke.exp
branch:sim/program_branch.hex:sim/exp/branch.exp
load:sim/program_load.hex:sim/exp/load.exp
lui:sim/program_lui.hex:sim/exp/lui.exp"

fail=0
for t in $TESTS; do
  IFS=: read -r name hex exp <<<"$t"
  vvp build/directed.vvp +HEX="$hex" +EXP="$exp" +DUMP="out/$name.dmem.hex" > "out/$name.txt" 2>&1
  if grep -q "^PASS" "out/$name.txt"; then
    echo "[PASS] $name"
  else
    echo "[FAIL] $name"; grep -E "MISMATCH|FAIL|error" "out/$name.txt" | head -5; fail=1
  fi
done
exit $fail
