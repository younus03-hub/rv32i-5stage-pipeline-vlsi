#!/usr/bin/env bash
# Runs every directed test against the RTL. Exit code 1 if any test fails.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p build out
iverilog -g2012 -DRTL_CHECKS -s tb_directed -o build/directed.vvp "${RTL_DIR:-rtl}"/*.sv tb/tb_directed.sv || exit 1

TESTS="smoke:sim/program.hex
branch:sim/program_branch.hex
load:sim/program_load.hex
lui:sim/program_lui.hex"
for f in sim/hz_*.hex sim/isa_*.hex; do
  TESTS="$TESTS
$(basename "$f" .hex):$f"
done

pass=0; fail=0
while IFS=: read -r name hex; do
  [ -z "$name" ] && continue
  vvp build/directed.vvp +HEX="$hex" +EXP="sim/exp/$name.exp" +CYCLES=200 \
      +DUMP="out/$name.dmem.hex" > "out/$name.txt" 2>&1
  if grep -q "^PASS" "out/$name.txt"; then
    echo "[PASS] $name"; pass=$((pass+1))
  else
    echo "[FAIL] $name"; grep -E "MISMATCH|FAIL|error" "out/$name.txt" | head -8
    fail=$((fail+1))
  fi
done <<< "$TESTS"
echo "Summary: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
