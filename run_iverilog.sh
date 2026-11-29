#!/usr/bin/env bash
set -euo pipefail

# Find the directory containing this script
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

# Create build directory
mkdir -p build

# Compile processor RTL and testbench
iverilog -g2012 \
    -s tb_rv32i_core \
    -o build/simv \
    rtl/*.sv \
    tb/tb_rv32i_core.sv

# Run simulation
vvp build/simv
