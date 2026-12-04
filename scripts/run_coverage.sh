#!/usr/bin/env bash
# Line + toggle coverage of the RTL, measured with Verilator over all directed tests and random seeds.
# usage: scripts/run_coverage.sh [random_seeds=30]
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
NSEEDS=${1:-30}
rm -rf build/vcov out/cov; mkdir -p build out/cov
verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style --coverage -DRTL_CHECKS --top-module tb_directed \
    -Mdir build/vcov -o Vtb rtl/*.sv tb/tb_directed.sv > out/cov/build.txt 2>&1 || { echo "verilator build failed, see out/cov/build.txt"; exit 1; }
fail=0
run() { b=$1; shift; build/vcov/Vtb "$@" > out/cov/$b.txt 2>&1
        if grep -q "^PASS" out/cov/$b.txt && [ -f coverage.dat ]; then mv coverage.dat out/cov/$b.dat; else echo "[FAIL] $b"; fail=1; fi; }
for f in sim/hz_*.hex sim/isa_*.hex; do b=$(basename "$f" .hex); run "$b" +HEX="$f" +EXP="sim/exp/$b.exp" +CYCLES=200; done
for pair in program:smoke program_branch:branch program_load:load program_lui:lui; do
  run "${pair##*:}" +HEX="sim/${pair%%:*}.hex" +EXP="sim/exp/${pair##*:}.exp" +CYCLES=200; done
for seed in $(seq 1 "$NSEEDS"); do
  python3 scripts/gen_random.py --seed "$seed" --len 60 --subword > out/cov/r.s
  python3 scripts/asm.py out/cov/r.s > out/cov/r.hex
  python3 scripts/rv32i_ref.py out/cov/r.hex --emit > out/cov/r.exp
  run "rand$seed" +HEX=out/cov/r.hex +EXP=out/cov/r.exp +CYCLES=600
done
verilator_coverage --write out/cov/merged.dat out/cov/*.dat > /dev/null
rm -rf out/cov/annot
verilator_coverage --annotate out/cov/annot --annotate-min 1 out/cov/merged.dat 2>&1 | grep "Total coverage"
printf '\n%-24s %8s %10s %8s\n' file points never-hit coverage
for f in out/cov/annot/rv32i_*.sv; do
  case "$f" in *mem_model*) continue;; esac
  tot=$(grep -cE '^[ %][0-9]{6}' "$f"); unc=$(grep -cE '^%[0-9]{6}' "$f")
  [ "$tot" -gt 0 ] && printf '%-24s %8d %10d %7d%%\n' "$(basename "$f")" "$tot" "$unc" $(( (tot-unc)*100/tot ))
done
echo; echo "Never-hit points (rv32i_*.sv, excluding the simulation memory model):"
grep -nE '^%[0-9]{6}' out/cov/annot/rv32i_*.sv | grep -v mem_model | cut -c1-140
exit $fail
