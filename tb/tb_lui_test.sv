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
    if (rst_n && |dmem_we) begin
  $display("STORE: ADDR=%h WDATA=%h WE=%b", dmem_addr, dmem_wdata, dmem_we);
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
        $readmemh("sim/program_lui.hex", mem.imem, 0, 18);
        repeat (3) @(posedge clk);
        rst_n <= 1'b1;

        repeat (80) @(posedge clk);

        // Program stores 42 to byte address 0x40.
        if (mem.dmem[16] !== 32'h12345000) begin
            $display("FAIL: expected dmem[16] = 0x12345000, got %h", mem.dmem[16]);
            $fatal;
        end

		$display("PASS: lui ok");

        // x0 must remain zero.
        
        
	// ADDI verification

	$display("========== REGISTER DEBUG ==========");
$display("====================================");
// ADD verification

// SUB verification

// Immediate ALU verification

// MEMORY DEBUG
$display("========== MEMORY DEBUG ==========");
$display("dmem[16] = %0d", mem.dmem[16]);
$display("dmem[17] = %0d", mem.dmem[17]);
$display("dmem[18] = %0d", mem.dmem[18]);
$display("dmem[19] = %0d", mem.dmem[19]);
$display("==================================");

// MEMORY VERIFICATION
if (mem.dmem[16] !== 32'h12345000)
    $fatal(1, "FAIL: Memory[16]");

if (mem.dmem[17] !== 32'h00001008)
    $fatal(1, "FAIL: Memory[17]");

if (mem.dmem[18] !== 32'd106)
    $fatal(1, "FAIL: Memory[18]");

if (mem.dmem[19] !== 32'd22)
    $fatal(1, "FAIL: Memory[19]");

$display("PASS: RV32I pipeline smoke test");
$finish;

    end
endmodule
