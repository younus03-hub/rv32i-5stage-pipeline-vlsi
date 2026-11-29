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

    // Memory arrays (names kept so the testbench can still load them)
    logic [31:0] imem [0:WORDS-1];
    logic [31:0] dmem [0:WORDS-1];

    // Word indices and range checks as continuous assigns
    logic [29:0] ia;
    logic [29:0] da;
    logic        ia_ok;
    logic        da_ok;

    assign ia    = imem_addr[31:2];
    assign da    = dmem_addr[31:2];
    assign ia_ok = (ia < WORDS);
    assign da_ok = (da < WORDS);

    // Asynchronous reads
    always_comb begin
        imem_rdata = 32'h00000013;   // default: NOP
        dmem_rdata = 32'd0;

        if (ia_ok)
            imem_rdata = imem[ia];

        if (dmem_re && da_ok)
            dmem_rdata = dmem[da];
    end

    // Synchronous byte-enable write
    always_ff @(posedge clk) begin
        if (rst_n && da_ok) begin
`ifndef SYNTHESIS
            if (dmem_we != 4'b0000)
                $display("STORE: addr=%h data=%h we=%b",
                         dmem_addr, dmem_wdata, dmem_we);
`endif
            if (dmem_we[0]) dmem[da][7:0]   <= dmem_wdata[7:0];
            if (dmem_we[1]) dmem[da][15:8]  <= dmem_wdata[15:8];
            if (dmem_we[2]) dmem[da][23:16] <= dmem_wdata[23:16];
            if (dmem_we[3]) dmem[da][31:24] <= dmem_wdata[31:24];
        end
    end

endmodule
