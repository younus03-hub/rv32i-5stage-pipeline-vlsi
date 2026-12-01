#!/bin/bash
RUN=${RUN:-$(ls -d designs/rv32i/runs/RUN_* | sort | tail -1)}
CELLS=${CELLS:-$(dirname $(find ~/.volare -path "*sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v" | head -1))}
for t in branch load lui; do
  echo "=== $t ==="
  iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY=#1 -o gl_$t.vvp tb/tb_${t}_test.sv rtl/rv32i_mem_model.sv $RUN/final/nl/rv32i_core.nl.v $CELLS/primitives.v $CELLS/sky130_fd_sc_hd.v 2>&1 | grep -v "cannot be synthes"
  vvp gl_$t.vvp | grep -E "PASS|FAIL|fatal"
done
