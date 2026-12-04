#!/usr/bin/env bash
# usage: [GENFLAGS=--subword] scripts/run_random.sh [first_seed=1] [last_seed=200] [len=60]
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
FIRST=${1:-1}; LAST=${2:-200}; LEN=${3:-60}
mkdir -p build out/random
iverilog -g2012 -DRTL_CHECKS -s tb_directed -o build/directed.vvp "${RTL_DIR:-rtl}"/*.sv tb/tb_directed.sv || exit 1
: > out/random/failed_seeds.txt
pass=0; fail=0
for seed in $(seq "$FIRST" "$LAST"); do
  b="out/random/s$seed"
  python3 scripts/gen_random.py --seed "$seed" --len "$LEN" ${GENFLAGS:-} > "$b.s" &&
  python3 scripts/asm.py "$b.s" > "$b.hex" &&
  python3 scripts/rv32i_ref.py "$b.hex" --emit > "$b.exp" || { echo "[GEN/MODEL ERROR] seed $seed"; echo "$seed" >> out/random/failed_seeds.txt; fail=$((fail+1)); continue; }
  vvp build/directed.vvp +HEX="$b.hex" +EXP="$b.exp" +CYCLES=600 > "$b.txt" 2>&1
  if grep -q "^PASS" "$b.txt"; then pass=$((pass+1)); rm -f "$b".*
  else fail=$((fail+1)); echo "$seed" >> out/random/failed_seeds.txt; echo "[FAIL] seed $seed"; grep MISMATCH "$b.txt" | head -3; fi
done
echo "Random regression: seeds $FIRST..$LAST, len=$LEN: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
