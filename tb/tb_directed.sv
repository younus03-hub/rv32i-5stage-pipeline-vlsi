`timescale 1ns/1ps
// Usage: vvp build/directed.vvp +HEX=<prog.hex> +EXP=<expected.exp> [+CYCLES=n] [+DUMP=<file>]
// .exp format: one "<dmem word index decimal> <expected hex>" per line, no comments.
// No hierarchical refs into dut, so it works for RTL and gate-level netlists.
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

        if ($value$plusargs("DUMP=%s", dump_file)) $writememh(dump_file, mem.dmem);

        if (errors == 0) $display("PASS: %0s (%0d words checked)", hex_file, checked);
        else begin
            $display("FAIL: %0s (%0d of %0d words wrong)", hex_file, errors, checked);
            $fatal(1);
        end
        $finish;
    end
endmodule
