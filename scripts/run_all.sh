#!/usr/bin/env bash
# One-command regression. usage: scripts/run_all.sh [--full]   (--full adds mutation test and coverage)
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
mkdir -p out/all; rm -f out/all/*.txt; : > out/all/summary.txt
total=0; bad=0
step() {  # step "<name>" cmd...
  local name=$1; shift; total=$((total+1))
  local log="out/all/$(printf '%02d' $total).txt"
  if "$@" > "$log" 2>&1; then r=PASS; else r=FAIL; bad=$((bad+1)); fi
  printf '%-4s %-34s %s\n' "$r" "$name" "$(grep -E 'Summary:|Random regression:|MODEL|SYNC OK|lint: clean|Mutation result:|Total coverage|assembled' "$log" | tail -1 | cut -c1-80)" | tee -a out/all/summary.txt
}
step "RTL copies in sync"             scripts/check_sync.sh
step "assemble test programs"         scripts/build_hex.sh
step "model agrees with expectations" scripts/check_model.sh
step "directed tests + assertions"    scripts/run_directed.sh
step "random 1-200 (word ops)"        scripts/run_random.sh 1 200 60
step "random 1-300 (sub-word ops)"    env GENFLAGS=--subword scripts/run_random.sh 1 300 60
step "random 1001-1100 (short)"       scripts/run_random.sh 1001 1100 15
step "lint (core, waivers only)"      scripts/run_verilator.sh
if [ "${1:-}" = "--full" ]; then
  step "mutation test"                scripts/mutation_test.sh 40
  step "coverage"                     scripts/run_coverage.sh 30
fi
echo "---- $((total-bad)) of $total steps passed; logs in out/all/ ----" | tee -a out/all/summary.txt
[ "$bad" -eq 0 ]
