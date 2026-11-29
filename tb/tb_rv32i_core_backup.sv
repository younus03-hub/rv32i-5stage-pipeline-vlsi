`timescale 1ns/1ps

module tb_rv32i_core;
    logic clk = 0;
    logic rst_n = 0;

    logic [31:0] imem_addr;
    logic [31:0] imem_rdata;
    logic [31:0] dmem_addr;
    logic [31:0] dmem_wdata;
    logic [3:0] dmem_we;
    logic dmem_re;
    logic [31:0] dmem_rdata;
    logic halted;

    always #5 clk = ~clk;

    rv32i_core dut (
        .clk(clk),
        .rst_n(rst_n),
        .imem_addr(imem_addr),
        .imem_rdata(imem_rdata),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we),
        .dmem_re(dmem_re),
        .dmem_rdata(dmem_rdata),
        .halted(halted)
    );

    rv32i_mem_model #(.WORDS(256)) mem (
        .clk(clk),
        .rst_n(rst_n),
        .imem_addr(imem_addr),
        .imem_rdata(imem_rdata),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we),
        .dmem_re(dmem_re),
        .dmem_rdata(dmem_rdata)
    );

    initial begin
        $readmemh("sim/program.hex", mem.mem, 0, 2);
        repeat (3) @(posedge clk);
        rst_n <= 1'b1;

        repeat (80) @(posedge clk);

        // Program stores 42 to byte address 0x40.
        if (mem.mem[16] !== 32'd42) begin
            $display("FAIL: expected mem[16] = 42, got %0d", mem.mem[16]);
            $fatal;
        end

        // x0 must remain zero.
        if (dut.rf.regs[0] !== 32'd0) begin
            $display("FAIL: x0 changed");
            $fatal;
        end

        $display("PASS: RV32I pipeline smoke test");
        $finish;
    end
endmodule
