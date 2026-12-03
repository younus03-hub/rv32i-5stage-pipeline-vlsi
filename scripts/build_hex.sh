#!/usr/bin/env bash
# Re-assembles every sim/asm/*.s into sim/<name>.hex
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
for s in sim/asm/*.s; do python3 scripts/asm.py "$s" > "sim/$(basename "$s" .s).hex"; done
echo "assembled $(ls sim/asm/*.s | wc -l) programs"
