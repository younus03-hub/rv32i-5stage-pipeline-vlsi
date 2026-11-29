module rv32i_alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [3:0]  op,
    output logic [31:0] y,
    output logic        zero
);

    localparam logic [3:0] ALU_ADD  = 4'd0;
    localparam logic [3:0] ALU_SUB  = 4'd1;
    localparam logic [3:0] ALU_AND  = 4'd2;
    localparam logic [3:0] ALU_OR   = 4'd3;
    localparam logic [3:0] ALU_XOR  = 4'd4;
    localparam logic [3:0] ALU_SLT  = 4'd5;
    localparam logic [3:0] ALU_SLTU = 4'd6;
    localparam logic [3:0] ALU_SLL  = 4'd7;
    localparam logic [3:0] ALU_SRL  = 4'd8;
    localparam logic [3:0] ALU_SRA  = 4'd9;

    // Shift amount and signed views as continuous assigns
    logic [4:0]         shamt;
    logic signed [31:0] a_s;
    logic signed [31:0] b_s;

    assign shamt = b[4:0];
    assign a_s   = a;
    assign b_s   = b;

    always_comb begin
        y = 32'd0;  // default: no latch

        case (op)
            ALU_ADD:  y = a + b;
            ALU_SUB:  y = a - b;
            ALU_AND:  y = a & b;
            ALU_OR:   y = a | b;
            ALU_XOR:  y = a ^ b;
            ALU_SLT:  y = (a_s < b_s) ? 32'd1 : 32'd0;
            ALU_SLTU: y = (a < b)     ? 32'd1 : 32'd0;
            ALU_SLL:  y = a << shamt;
            ALU_SRL:  y = a >> shamt;
            ALU_SRA:  y = a_s >>> shamt;
            default:  y = 32'd0;
        endcase
    end

    assign zero = (y == 32'd0);

endmodule
