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

	// PIPELINE STORE DEBUG
always @(posedge clk) begin
    if (rst_n && dut.id_ex_valid && dut.id_ex_mem_write) begin
        $display("STORE DEBUG: PC=%h RS2=%0d IMM=%0d RESULT=%h",
            dut.id_ex_pc,
            dut.id_ex_rs2,
            dut.id_ex_imm,
            dut.ex_result
        );
    end
end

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
        $readmemh("sim/program.hex", mem.imem, 0, 18);
        repeat (3) @(posedge clk);
        rst_n <= 1'b1;

        repeat (80) @(posedge clk);

        // Program stores 42 to byte address 0x40.
        if (mem.dmem[16] !== 32'd42) begin
            $display("FAIL: expected dmem[16] = 42, got %0d", mem.dmem[16]);
            $fatal;
        end

		$display("PASS: dmem[16] = 42");

        // x0 must remain zero.
        if (dut.rf.regs[0] !== 32'd0) begin
            $display("FAIL: x0 changed");
            $fatal;
        end
        
	// ADDI verification
if (dut.rf.regs[1] !== 32'd42)
    $fatal(1, "FAIL: x1 expected 42");

	$display("========== REGISTER DEBUG ==========");
$display("x1 = %0d", dut.rf.regs[1]);
$display("x2 = %0d", dut.rf.regs[2]);
$display("x3 = %0d", dut.rf.regs[3]);
$display("x4 = %0d", dut.rf.regs[4]);
$display("x5 = %0d", dut.rf.regs[5]);
$display("====================================");
// ADD verification
if (dut.rf.regs[4] !== 32'd106)
    $fatal(1, "FAIL: ADD result incorrect");

// SUB verification
if (dut.rf.regs[5] !== 32'd22)
    $fatal(1, "FAIL: SUB result incorrect");

// Immediate ALU verification
if (dut.rf.regs[3] !== 32'd50)
    $fatal(1, "FAIL: ADDI result incorrect");

// MEMORY DEBUG
$display("========== MEMORY DEBUG ==========");
$display("dmem[16] = %0d", mem.dmem[16]);
$display("dmem[17] = %0d", mem.dmem[17]);
$display("dmem[18] = %0d", mem.dmem[18]);
$display("dmem[19] = %0d", mem.dmem[19]);
$display("==================================");

// MEMORY VERIFICATION
if (mem.dmem[16] !== 32'd42)
    $fatal(1, "FAIL: Memory[16]");

if (mem.dmem[17] !== 32'd50)
    $fatal(1, "FAIL: Memory[17]");

if (mem.dmem[18] !== 32'd106)
    $fatal(1, "FAIL: Memory[18]");

if (mem.dmem[19] !== 32'd22)
    $fatal(1, "FAIL: Memory[19]");

$display("PASS: RV32I pipeline smoke test");
$finish;

    end
endmodule
