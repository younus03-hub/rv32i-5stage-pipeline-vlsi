#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p build
iverilog -g2012 -s tb_rv32i_core -o build/simv rtl/*.sv tb/tb_rv32i_core.sv
vvp build/simv
