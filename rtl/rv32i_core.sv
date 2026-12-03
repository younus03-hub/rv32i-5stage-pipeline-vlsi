
module rv32i_core ( input logic clk, input logic rst_n,

    output logic [31:0] imem_addr, input logic [31:0] imem_rdata,

    output logic [31:0] dmem_addr, output logic [31:0] dmem_wdata, 
    output logic [3:0] dmem_we, output logic dmem_re, input logic 
    [31:0] dmem_rdata,

    output logic halted );
    localparam ALU_ADD = 4'd0;

    logic [31:0] pc;

    // IF/ID
    logic if_id_valid; logic [31:0] if_id_pc, if_id_instr;

    // ID/EX
    logic id_ex_valid; logic [31:0] id_ex_pc, id_ex_rs1_val, 
    id_ex_rs2_val, id_ex_imm; logic [4:0] id_ex_rs1, id_ex_rs2, 
    id_ex_rd; logic [2:0] id_ex_funct3; logic id_ex_reg_write, 
    id_ex_mem_write, id_ex_mem_read, id_ex_mem_to_reg; logic 
    id_ex_alu_src_imm, id_ex_branch, id_ex_jump, id_ex_jalr; logic 
    [3:0] id_ex_alu_op;

    // EX/MEM
    logic ex_mem_valid; logic [31:0] ex_mem_alu_result, 
    ex_mem_rs2_val, ex_mem_pc4; logic [4:0] ex_mem_rd; logic 
    ex_mem_reg_write, ex_mem_mem_write, ex_mem_mem_read, 
    ex_mem_mem_to_reg, ex_mem_jump; logic [2:0] ex_mem_funct3;

    // MEM/WB
    logic mem_wb_valid; logic [31:0] mem_wb_mem_data, 
    mem_wb_alu_result, mem_wb_pc4; logic [4:0] mem_wb_rd; logic 
    mem_wb_reg_write, mem_wb_mem_to_reg, mem_wb_jump;

    // Decode
    logic [4:0] if_id_rs1, if_id_rs2, if_id_rd; logic [31:0] 
    rf_rdata1, rf_rdata2; logic [31:0] imm_i, imm_s, imm_b, imm_u, 
    imm_j; logic dec_reg_write, dec_mem_write, dec_mem_read, 
    dec_mem_to_reg; logic dec_alu_src_imm, dec_branch, dec_jump, 
    dec_jalr; logic [3:0] dec_alu_op; logic [2:0] dec_funct3;

    // Hazard/forwarding
    logic id_ex_lui, id_ex_auipc; logic [31:0] ex_alu_a; logic stall; logic [1:0] forward_a, forward_b; logic [31:0] 
    wb_data; logic [31:0] ex_a, ex_b_reg, ex_b_alu; logic [31:0] 
    ex_result; logic ex_zero; logic branch_taken; logic [31:0] 
    branch_target;

    assign imem_addr = pc;

    assign if_id_rs1 = if_id_instr[19:15]; assign if_id_rs2 = 
    if_id_instr[24:20]; assign if_id_rd = if_id_instr[11:7];

    rv32i_regfile rf ( .clk(clk), .rst_n(rst_n), 
        .we(mem_wb_reg_write && mem_wb_valid), .waddr(mem_wb_rd), 
        .wdata(wb_data), .raddr1(if_id_rs1), .raddr2(if_id_rs2), 
        .rdata1(rf_rdata1), .rdata2(rf_rdata2)
    );

    rv32i_imm_gen immgen ( .instr(if_id_instr), .imm_i(imm_i), 
        .imm_s(imm_s), .imm_b(imm_b), .imm_u(imm_u), .imm_j(imm_j)
    );

    rv32i_decoder dec ( .instr(if_id_instr), 
        .reg_write(dec_reg_write), .mem_write(dec_mem_write), 
        .mem_read(dec_mem_read), .mem_to_reg(dec_mem_to_reg), 
        .alu_src_imm(dec_alu_src_imm), .branch(dec_branch), 
        .jump(dec_jump), .jalr(dec_jalr), .alu_op(dec_alu_op), 
        .funct3(dec_funct3)
    );

    rv32i_hazard_unit hu ( .id_ex_mem_read(id_ex_mem_read && 
        id_ex_valid), .id_ex_rd(id_ex_rd), .if_id_rs1(if_id_rs1), 
        .if_id_rs2(if_id_rs2), .stall(stall)
    );

    rv32i_forward_unit fu ( .ex_rs1(id_ex_rs1), .ex_rs2(id_ex_rs2), 
        .ex_mem_reg_write(ex_mem_reg_write && ex_mem_valid && 
        !ex_mem_mem_to_reg), .ex_mem_rd(ex_mem_rd), 
        .mem_wb_reg_write(mem_wb_reg_write && mem_wb_valid), 
        .mem_wb_rd(mem_wb_rd), .forward_a(forward_a), 
        .forward_b(forward_b)
    );

    always_comb begin case (forward_a)
            2'b10: ex_a = ex_mem_alu_result; 2'b01: ex_a = wb_data; 
            default: ex_a = id_ex_rs1_val;
        endcase

        case (forward_b) 2'b10: ex_b_reg = ex_mem_alu_result; 2'b01: 
            ex_b_reg = wb_data; default: ex_b_reg = id_ex_rs2_val;
        endcase

        ex_b_alu = id_ex_alu_src_imm ? id_ex_imm : ex_b_reg;
        ex_alu_a = id_ex_lui ? 32'd0 : (id_ex_auipc ? id_ex_pc : ex_a); end

    rv32i_alu alu ( .a(ex_alu_a), .b(ex_b_alu), .op(id_ex_alu_op), 
        .y(ex_result), .zero(ex_zero)
    );

        always_comb begin
        branch_target = id_ex_pc + id_ex_imm;

        if (id_ex_jalr)
            branch_target = (ex_a + id_ex_imm) & 32'hfffffffe;

        branch_taken = 1'b0;

        if (id_ex_jump)
            branch_taken = 1'b1;

        else if (id_ex_branch) begin
            case (id_ex_funct3)
                3'b000: branch_taken = ex_zero;
                3'b001: branch_taken = !ex_zero;
                3'b100: branch_taken = ($signed(ex_a) < $signed(ex_b_reg));
                3'b101: branch_taken = ($signed(ex_a) >= $signed(ex_b_reg));
                3'b110: branch_taken = (ex_a < ex_b_reg);
                3'b111: branch_taken = (ex_a >= ex_b_reg);
                default: branch_taken = 1'b0;
            endcase
        end
    end

    always_comb begin
        wb_data = mem_wb_mem_to_reg ? mem_wb_mem_data : mem_wb_alu_result;

        if (mem_wb_jump)
            wb_data = mem_wb_pc4;
    end

    assign dmem_addr = ex_mem_alu_result; assign dmem_wdata = st_wdata; assign dmem_re = ex_mem_mem_read && 
    ex_mem_valid; assign dmem_we = (ex_mem_mem_write && 
    ex_mem_valid) ? st_we : 4'b0000;

    // ---- Phase 6: sub-word loads/stores (MEM stage) ----
    // Bit slices are continuous assigns (no constant selects inside always_comb).
    logic [1:0]  mem_off;
    logic        mem_off1;
    logic [7:0]  st_byte;
    logic [15:0] st_half;
    logic [7:0]  ld_b0, ld_b1, ld_b2, ld_b3;
    logic [15:0] ld_h0, ld_h1;
    assign mem_off  = ex_mem_alu_result[1:0];
    assign mem_off1 = ex_mem_alu_result[1];
    assign st_byte  = ex_mem_rs2_val[7:0];
    assign st_half  = ex_mem_rs2_val[15:0];
    assign ld_b0    = dmem_rdata[7:0];
    assign ld_b1    = dmem_rdata[15:8];
    assign ld_b2    = dmem_rdata[23:16];
    assign ld_b3    = dmem_rdata[31:24];
    assign ld_h0    = dmem_rdata[15:0];
    assign ld_h1    = dmem_rdata[31:16];

    // Store: byte-enable and lane replication from funct3 and addr[1:0].
    // Illegal store funct3 values write nothing.
    logic [3:0]  st_we;
    logic [31:0] st_wdata;
    always_comb begin
        st_we    = 4'b0000;
        st_wdata = ex_mem_rs2_val;
        case (ex_mem_funct3)
            3'b000: begin                                   // SB
                st_wdata = {4{st_byte}};
                st_we    = 4'b0001 << mem_off;
            end
            3'b001: begin                                   // SH
                st_wdata = {2{st_half}};
                st_we    = mem_off1 ? 4'b1100 : 4'b0011;
            end
            3'b010:  st_we = 4'b1111;                       // SW
            default: st_we = 4'b0000;
        endcase
    end

    // Load: select byte/half lane, then sign- or zero-extend, before the MEM/WB register
    // (keeps this logic off the WB-to-EX forwarding path).
    logic [7:0]  ld_byte;
    logic [15:0] ld_half;
    logic        ld_sign_b, ld_sign_h;
    logic [31:0] ld_data;
    assign ld_byte   = (mem_off == 2'd0) ? ld_b0 :
                       (mem_off == 2'd1) ? ld_b1 :
                       (mem_off == 2'd2) ? ld_b2 : ld_b3;
    assign ld_half   = mem_off1 ? ld_h1 : ld_h0;
    assign ld_sign_b = ld_byte[7];
    assign ld_sign_h = ld_half[15];
    always_comb begin
        ld_data = dmem_rdata;                               // LW and illegal funct3
        case (ex_mem_funct3)
            3'b000:  ld_data = {{24{ld_sign_b}}, ld_byte};  // LB
            3'b100:  ld_data = {24'd0, ld_byte};            // LBU
            3'b001:  ld_data = {{16{ld_sign_h}}, ld_half};  // LH
            3'b101:  ld_data = {16'd0, ld_half};            // LHU
            default: ld_data = dmem_rdata;
        endcase
    end

`ifndef SYNTHESIS
    // Misaligned halfword/word accesses are unsupported: warn in simulation.
    always @(posedge clk) begin
        if (rst_n && ex_mem_valid && (ex_mem_mem_read || ex_mem_mem_write)) begin
            if ((ex_mem_funct3[1:0] == 2'b10 && ex_mem_alu_result[1:0] != 2'b00) ||
                (ex_mem_funct3[1:0] == 2'b01 && ex_mem_alu_result[0]   != 1'b0))
                $warning("misaligned access: addr=%h funct3=%b", ex_mem_alu_result, ex_mem_funct3);
        end
    end
`endif

    assign halted = 1'b0;

    always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) 
        begin
            pc <= 32'd0; if_id_valid <= 1'b0; if_id_pc <= 0; 
            if_id_instr <= 32'h00000013;

            id_ex_valid <= 1'b0; id_ex_pc <= 0; id_ex_rs1_val <= 0; 
            id_ex_rs2_val <= 0; id_ex_imm <= 0; id_ex_rs1 <= 0; 
            id_ex_rs2 <= 0; id_ex_rd <= 0; id_ex_funct3 <= 0; 
            id_ex_reg_write <= 0; id_ex_mem_write <= 0; 
            id_ex_mem_read <= 0; id_ex_mem_to_reg <= 0; 
            id_ex_alu_src_imm <= 0; id_ex_branch <= 0; id_ex_jump <= 
            0; id_ex_jalr <= 0; id_ex_alu_op <= ALU_ADD; id_ex_lui <= 0; id_ex_auipc <= 0;

            ex_mem_valid <= 0; ex_mem_alu_result <= 0; 
            ex_mem_rs2_val <= 0; ex_mem_pc4 <= 0; ex_mem_rd <= 0; 
            ex_mem_reg_write <= 0; ex_mem_mem_write <= 0; 
            ex_mem_mem_read <= 0; ex_mem_mem_to_reg <= 0; ex_mem_jump <=0; ex_mem_funct3 <= 0;

            mem_wb_valid <= 0; mem_wb_mem_data <= 0; 
            mem_wb_alu_result <= 0; mem_wb_pc4 <= 0; mem_wb_rd <= 0; 
            mem_wb_reg_write <= 0; mem_wb_mem_to_reg <= 0; 
            mem_wb_jump <= 0;
        end else begin
            // MEM/WB
            mem_wb_valid <= ex_mem_valid; mem_wb_mem_data <= ld_data; mem_wb_alu_result <= ex_mem_alu_result; 
            mem_wb_pc4 <= ex_mem_pc4; mem_wb_rd <= ex_mem_rd; 
            mem_wb_reg_write <= ex_mem_reg_write; mem_wb_mem_to_reg 
            <= ex_mem_mem_to_reg; mem_wb_jump <= ex_mem_jump;

            // EX/MEM
            ex_mem_valid <= id_ex_valid; ex_mem_alu_result <= 
            ex_result; ex_mem_rs2_val <= ex_b_reg; ex_mem_pc4 <= 
            id_ex_pc + 32'd4; ex_mem_rd <= id_ex_rd; 
            ex_mem_reg_write <= id_ex_reg_write; ex_mem_mem_write <= 
            id_ex_mem_write; ex_mem_mem_read <= id_ex_mem_read; 
            ex_mem_jump <= id_ex_jump; ex_mem_mem_to_reg <= id_ex_mem_to_reg; ex_mem_funct3 <= id_ex_funct3;

            if (branch_taken && id_ex_valid) begin pc <= branch_target; if_id_valid 
                <= 1'b0; if_id_pc <= 0; if_id_instr <= 32'h00000013; 
                id_ex_valid <= 1'b0; id_ex_reg_write <= 0; 
                id_ex_mem_write <= 0; id_ex_mem_read <= 0; 
                id_ex_branch <= 0; id_ex_jump <= 0;
            end else if (stall) begin pc <= pc; if_id_valid <= 
                if_id_valid; if_id_pc <= if_id_pc; if_id_instr <= 
                if_id_instr;

                id_ex_valid <= 1'b0; id_ex_reg_write <= 0; 
                id_ex_mem_write <= 0; id_ex_mem_read <= 0; 
                id_ex_mem_to_reg <= 0; id_ex_branch <= 0; id_ex_jump 
                <= 0; id_ex_jalr <= 0;
            end else begin pc <= pc + 32'd4;

                if_id_valid <= 1'b1; if_id_pc <= pc; if_id_instr <= 
                imem_rdata;

                id_ex_valid <= if_id_valid;
id_ex_pc    <= if_id_pc;
id_ex_rs1   <= if_id_rs1;
id_ex_rs2   <= if_id_rs2;

id_ex_imm <= (if_id_instr[6:0] == 7'b0100011) ? imm_s :
             (if_id_instr[6:0] == 7'b1100011) ? imm_b :
             (if_id_instr[6:0] == 7'b1101111) ? imm_j :
             (if_id_instr[6:0] == 7'b0110111 ||
              if_id_instr[6:0] == 7'b0010111) ? imm_u :
             imm_i;
                // WB-to-ID forwarding: handle simultaneous register 
                // write and read
if (mem_wb_valid && mem_wb_reg_write && (mem_wb_rd != 5'd0) && 
    (mem_wb_rd == if_id_rs1)) id_ex_rs1_val <= wb_data;
else id_ex_rs1_val <= rf_rdata1;

if (mem_wb_valid && mem_wb_reg_write && (mem_wb_rd != 5'd0) && 
    (mem_wb_rd == if_id_rs2)) id_ex_rs2_val <= wb_data;
else id_ex_rs2_val <= rf_rdata2;
                id_ex_rd <= if_id_rd; id_ex_funct3 <= dec_funct3; 
                id_ex_reg_write <= dec_reg_write; id_ex_mem_write <= 
                dec_mem_write; id_ex_mem_read <= dec_mem_read; 
                id_ex_mem_to_reg <= dec_mem_to_reg; 
                id_ex_alu_src_imm <= dec_alu_src_imm; id_ex_branch 
                <= dec_branch; id_ex_jump <= dec_jump; id_ex_jalr <= 
                dec_jalr; id_ex_alu_op <= dec_alu_op; id_ex_lui <= (if_id_instr[6:0]==7'b0110111); id_ex_auipc <= (if_id_instr[6:0]==7'b0010111);
            end end
    end

    // Basic invariants useful for simulation/formal checking. Basic 
    // invariant: RISC-V x0 must always remain zero.
`ifndef SYNTHESIS always @(posedge clk) begin
    if (rst_n && rf.regs[0] !== 32'd0) begin
        $error("ASSERTION FAILED: Register x0 is not zero!"); end
end `endif endmodule
