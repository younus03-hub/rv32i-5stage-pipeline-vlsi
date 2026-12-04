`timescale 1ns/1ps
// Usage: vvp build/directed.vvp +HEX=<prog.hex> +EXP=<expected.exp> [+CYCLES=n] [+DUMP=<file>]
module tb_directed;
    logic clk = 0;
    logic rst_n = 0;
    logic [31:0] imem_addr, imem_rdata, dmem_addr, dmem_wdata, dmem_rdata;
    logic [3:0]  dmem_we;
    logic        dmem_re, halted;

    always #5 clk = ~clk;

    rv32i_core dut (
        .clk(clk), .rst_n(rst_n),
        .imem_addr(imem_addr), .imem_rdata(imem_rdata),
        .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we), .dmem_re(dmem_re), .dmem_rdata(dmem_rdata),
        .halted(halted)
    );

    rv32i_mem_model #(.WORDS(256)) mem (
        .clk(clk), .rst_n(rst_n),
        .imem_addr(imem_addr), .imem_rdata(imem_rdata),
        .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we), .dmem_re(dmem_re), .dmem_rdata(dmem_rdata)
    );

`ifdef RTL_CHECKS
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

    string  hex_file, exp_file, dump_file;
    integer fd, idx, errors, checked, ncycles, i;
    logic [31:0] exp_val;

    initial begin
        if (!$value$plusargs("HEX=%s", hex_file)) begin
            $display("FAIL: +HEX not given"); $fatal(1);
        end
        if (!$value$plusargs("EXP=%s", exp_file)) begin
            $display("FAIL: +EXP not given"); $fatal(1);
        end
        if (!$value$plusargs("CYCLES=%d", ncycles)) ncycles = 120;

        for (i = 0; i < 256; i = i + 1) begin
            mem.imem[i] = 32'h00000013;   // NOP fill
            mem.dmem[i] = 32'h00000000;
        end
        $readmemh(hex_file, mem.imem);

        repeat (3) @(posedge clk);
        rst_n <= 1'b1;
        repeat (ncycles) @(posedge clk);

        fd = $fopen(exp_file, "r");
        if (fd == 0) begin
            $display("FAIL: cannot open %s", exp_file); $fatal(1);
        end
        errors = 0; checked = 0;
        while ($fscanf(fd, "%d %h", idx, exp_val) == 2) begin
            checked = checked + 1;
            if (mem.dmem[idx] !== exp_val) begin
                $display("MISMATCH dmem[%0d]: expected %h, got %h", idx, exp_val, mem.dmem[idx]);
                errors = errors + 1;
            end
        end
        $fclose(fd);
`ifdef RTL_CHECKS
        errors = errors + assert_fails;
`endif

        if ($value$plusargs("DUMP=%s", dump_file)) $writememh(dump_file, mem.dmem);

`ifdef VERILATOR
        $c("Verilated::threadContextp()->coveragep()->write(\"coverage.dat\");");
`endif
        if (errors == 0) $display("PASS: %0s (%0d words checked)", hex_file, checked);
        else begin
            $display("FAIL: %0s (%0d of %0d words wrong)", hex_file, errors, checked);
            $fatal(1);
        end
        $finish;
    end
endmodule
