module rv32i_decoder (
    input  logic [31:0] instr,
    output logic        reg_write,
    output logic        mem_write,
    output logic        mem_read,
    output logic        mem_to_reg,
    output logic        alu_src_imm,
    output logic        branch,
    output logic        jump,
    output logic        jalr,
    output logic [3:0]  alu_op,
    output logic [2:0]  funct3
);
    localparam ALU_ADD = 4'd0;
    localparam ALU_SUB = 4'd1;
    localparam ALU_AND = 4'd2;
    localparam ALU_OR  = 4'd3;
    localparam ALU_XOR = 4'd4;
    localparam ALU_SLT = 4'd5;
    localparam ALU_SLTU= 4'd6;
    localparam ALU_SLL = 4'd7;
    localparam ALU_SRL = 4'd8;
    localparam ALU_SRA = 4'd9;

    logic [6:0] opcode;
    logic [6:0] funct7;

    always_comb begin
        opcode = instr[6:0];
        funct3 = instr[14:12];
        funct7 = instr[31:25];

        reg_write = 0;
        mem_write = 0;
        mem_read = 0;
        mem_to_reg = 0;
        alu_src_imm = 0;
        branch = 0;
        jump = 0;
        jalr = 0;
        alu_op = ALU_ADD;

        unique case (opcode)
            7'b0110011: begin // R-type
                reg_write = 1;
                unique case ({funct7[5], funct3})
                    4'b0000: alu_op = ALU_ADD;
                    4'b1000: alu_op = ALU_SUB;
                    4'b0001: alu_op = ALU_SLL;
                    4'b0010: alu_op = ALU_SLT;
                    4'b0011: alu_op = ALU_SLTU;
                    4'b0100: alu_op = ALU_XOR;
                    4'b0101: alu_op = ALU_SRL;
                    4'b1101: alu_op = ALU_SRA;
                    4'b0110: alu_op = ALU_OR;
                    4'b0111: alu_op = ALU_AND;
                    default:  alu_op = ALU_ADD;
                endcase
            end
            7'b0010011: begin // I-type ALU
                reg_write = 1;
                alu_src_imm = 1;
                unique case (funct3)
                    3'b000: alu_op = ALU_ADD;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    3'b100: alu_op = ALU_XOR;
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;
                    3'b001: alu_op = ALU_SLL;
                    3'b101: alu_op = funct7[5] ? ALU_SRA : ALU_SRL;
                    default: alu_op = ALU_ADD;
                endcase
            end
            7'b0000011: begin // LW
                reg_write = 1;
                mem_read = 1;
                mem_to_reg = 1;
                alu_src_imm = 1;
                alu_op = ALU_ADD;
            end
            7'b0100011: begin // SW
                mem_write = 1;
                alu_src_imm = 1;
                alu_op = ALU_ADD;
            end
            7'b1100011: begin // conditional branch
                branch = 1;
                alu_op = ALU_SUB;
            end
            7'b1101111: begin // JAL
                reg_write = 1;
                jump = 1;
            end
            7'b1100111: begin // JALR
                reg_write = 1;
                jump = 1;
                jalr = 1;
                alu_src_imm = 1;
                alu_op = ALU_ADD;
            end
            7'b0110111: begin // LUI
                reg_write = 1;
                alu_src_imm = 1;
                alu_op = ALU_ADD;
            end
            7'b0010111: begin // AUIPC
                reg_write = 1;
                alu_src_imm = 1;
                alu_op = ALU_ADD;
            end
            default: begin end
        endcase
    end
endmodule
