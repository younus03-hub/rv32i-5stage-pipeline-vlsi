module rv32i_mem_model #(
    parameter integer WORDS = 256
) (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] imem_addr,
    output logic [31:0] imem_rdata,
    input  logic [31:0] dmem_addr,
    input  logic [31:0] dmem_wdata,
    input  logic [3:0]  dmem_we,
    input  logic        dmem_re,
    output logic [31:0] dmem_rdata
);
    logic [31:0] mem [0:WORDS-1];
    integer i;
    integer ia;
    integer da;

    always_comb begin
        ia = imem_addr[31:2];
        da = dmem_addr[31:2];
        if ((ia >= 0) && (ia < WORDS))
            imem_rdata = mem[ia];
        else
            imem_rdata = 32'h00000013; // NOP
        if (dmem_re && (da >= 0) && (da < WORDS))
            dmem_rdata = mem[da];
        else
            dmem_rdata = 32'd0;
    end

    always_ff @(posedge clk) begin
        if (rst_n) begin
            if (dmem_we[0]) mem[da][7:0]   <= dmem_wdata[7:0];
            if (dmem_we[1]) mem[da][15:8]  <= dmem_wdata[15:8];
            if (dmem_we[2]) mem[da][23:16] <= dmem_wdata[23:16];
            if (dmem_we[3]) mem[da][31:24] <= dmem_wdata[31:24];
        end
    end
endmodule
