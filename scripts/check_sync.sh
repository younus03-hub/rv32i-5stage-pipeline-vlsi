#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
status=0
for f in rtl/*.sv; do
  b=$(basename "$f")
  [ "$b" = "rv32i_mem_model.sv" ] && continue   # simulation-only model
  if ! diff -q "$f" "designs/rv32i/src/$b" >/dev/null 2>&1; then
    echo "DIFF: $b"; status=1
  fi
done
for f in designs/rv32i/src/*.sv; do
  [ -f "rtl/$(basename "$f")" ] || { echo "ONLY IN src: $f"; status=1; }
done
[ $status -eq 0 ] && echo "SYNC OK"
exit $status
