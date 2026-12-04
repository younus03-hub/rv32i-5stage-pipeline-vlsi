#!/usr/bin/env python3
"""Phase 7: adds simulation-only pipeline assertions to tb/tb_directed.sv (enabled with -DRTL_CHECKS)
and lets the runners use a different RTL folder (RTL_DIR). Each edit must match exactly once."""
import re, sys

CHECKS = r'''`ifdef RTL_CHECKS
    // ---- simulation-only pipeline assertions (RTL runs only; they probe dut internals) ----
    integer assert_fails = 0;
    logic   prev_rst = 1'b0, prev_stall = 1'b0, prev_taken = 1'b0;
    `define CHK(cond, msg) if (!(cond)) begin $display("ASSERT FAIL @%0t: %s", $time, msg); assert_fails = assert_fails + 1; end
    always @(posedge clk) begin
        prev_rst   <= rst_n;
        prev_stall <= dut.stall;
        prev_taken <= dut.branch_taken && dut.id_ex_valid;
        if (rst_n) begin
            `CHK(dut.rf.regs[0] === 32'd0,                       "x0 is not zero")
            `CHK((^{imem_addr, dmem_we, dmem_re}) !== 1'bx,       "unknown value on memory interface")
            `CHK(imem_addr[1:0] == 2'b00,                        "pc not word aligned")
            `CHK(dut.forward_a != 2'b11 && dut.forward_b != 2'b11, "illegal forward select")
            `CHK(dmem_we == 4'b0000 || dut.ex_mem_valid,         "store enable from an invalid instruction")
            if (prev_rst && prev_stall && !prev_taken)
                `CHK(dut.id_ex_valid == 1'b0,                    "no bubble inserted after load-use stall")
            if (prev_rst && prev_taken)
                `CHK(dut.if_id_valid == 1'b0,                    "IF/ID not flushed after taken branch")
        end
    end
`endif

    string  hex_file, exp_file, dump_file;'''

def patch(path, edits):
    s = open(path).read()
    for pat, rep in edits:
        s, n = re.subn(pat, lambda m, r=rep: r, s)
        if n != 1: sys.exit(f'{path}: pattern matched {n} times (expected 1): {pat[:60]!r}')
    open(path, 'w').write(s); print('patched', path)

patch('tb/tb_directed.sv', [
 (r"    string  hex_file, exp_file, dump_file;", CHECKS),
 (r"        \$fclose\(fd\);\n",
  "        $fclose(fd);\n`ifdef RTL_CHECKS\n        errors = errors + assert_fails;\n`endif\n"),
 # Verilator --binary does not write coverage by itself in all versions: do it explicitly (ignored by Icarus)
 (r'        if \(errors == 0\) \$display\("PASS:',
  '`ifdef VERILATOR\n        $c("Verilated::threadContextp()->coveragep()->write(\\"coverage.dat\\");");\n`endif\n        if (errors == 0) $display("PASS:'),
])
patch('scripts/run_directed.sh', [
 (r"iverilog -g2012 -s tb_directed -o build/directed\.vvp rtl/\*\.sv tb/tb_directed\.sv",
  'iverilog -g2012 -DRTL_CHECKS -s tb_directed -o build/directed.vvp "${RTL_DIR:-rtl}"/*.sv tb/tb_directed.sv'),
])
patch('scripts/run_random.sh', [
 (r"iverilog -g2012 -s tb_directed -o build/directed\.vvp rtl/\*\.sv tb/tb_directed\.sv",
  'iverilog -g2012 -DRTL_CHECKS -s tb_directed -o build/directed.vvp "${RTL_DIR:-rtl}"/*.sv tb/tb_directed.sv'),
])
