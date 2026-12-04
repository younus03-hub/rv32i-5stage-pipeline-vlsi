#!/usr/bin/env python3
"""Phase 6 RTL change: adds LB/LH/LBU/LHU/SB/SH to rtl/rv32i_core.sv.
Every edit must match exactly once; otherwise NOTHING is written (git diff stays clean)."""
import re, sys
PATH = 'rtl/rv32i_core.sv'
s = open(PATH).read()

NEW_LOGIC = '''// ---- Phase 6: sub-word loads/stores (MEM stage) ----
    // Store: byte-enable and lane replication from funct3 and addr[1:0].
    // Illegal store funct3 values write nothing.
    logic [3:0]  st_we;
    logic [31:0] st_wdata;
    always_comb begin
        st_we    = 4'b0000;
        st_wdata = ex_mem_rs2_val;
        case (ex_mem_funct3)
            3'b000: begin                                   // SB
                st_wdata = {4{ex_mem_rs2_val[7:0]}};
                st_we    = 4'b0001 << ex_mem_alu_result[1:0];
            end
            3'b001: begin                                   // SH
                st_wdata = {2{ex_mem_rs2_val[15:0]}};
                st_we    = ex_mem_alu_result[1] ? 4'b1100 : 4'b0011;
            end
            3'b010:  st_we = 4'b1111;                       // SW
            default: st_we = 4'b0000;
        endcase
    end

    // Load: select byte/half lane, then sign- or zero-extend, before the MEM/WB register
    // (keeps this logic off the WB-to-EX forwarding path).
    logic [31:0] ld_data;
    logic [7:0]  ld_byte;
    logic [15:0] ld_half;
    always_comb begin
        ld_byte = 8'd0;
        ld_half = 16'd0;
        ld_data = dmem_rdata;                               // LW and illegal funct3
        case (ex_mem_funct3)
            3'b000, 3'b100: begin                           // LB / LBU
                case (ex_mem_alu_result[1:0])
                    2'd0:    ld_byte = dmem_rdata[7:0];
                    2'd1:    ld_byte = dmem_rdata[15:8];
                    2'd2:    ld_byte = dmem_rdata[23:16];
                    default: ld_byte = dmem_rdata[31:24];
                endcase
                ld_data = ex_mem_funct3[2] ? {24'd0, ld_byte} : {{24{ld_byte[7]}}, ld_byte};
            end
            3'b001, 3'b101: begin                           // LH / LHU
                ld_half = ex_mem_alu_result[1] ? dmem_rdata[31:16] : dmem_rdata[15:0];
                ld_data = ex_mem_funct3[2] ? {16'd0, ld_half} : {{16{ld_half[15]}}, ld_half};
            end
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

    assign halted = 1'b0;'''

edits = [
 # declaration: replace the old 4-bit ex_mem_we register with a funct3 register
 (r"logic \[3:0\] ex_mem_we;", "logic [2:0] ex_mem_funct3;"),
 # reset value
 (r"ex_mem_we\s*<=\s*0;", "ex_mem_funct3 <= 0;"),
 # per-cycle update (was: word-store enable only for funct3 == 010)
 (r"ex_mem_we\s*<=\s*\(id_ex_mem_write\s*&&\s*\(id_ex_funct3\s*==\s*3'b010\)\)\s*\?\s*4'b1111\s*:\s*4'b0000;",
  "ex_mem_funct3 <= id_ex_funct3;"),
 # loaded data now goes through the lane/extend logic
 (r"mem_wb_mem_data\s*<=\s*dmem_rdata;", "mem_wb_mem_data <= ld_data;"),
 # memory outputs
 (r"assign\s+dmem_wdata\s*=\s*ex_mem_rs2_val;", "assign dmem_wdata = st_wdata;"),
 (r"\?\s*ex_mem_we\s*:\s*4'b0000;", "? st_we : 4'b0000;"),
 # new logic block, placed before the halted tie-off
 (r"assign\s+halted\s*=\s*1'b0;", NEW_LOGIC),
]
for pat, rep in edits:
    s, n = re.subn(pat, lambda m, r=rep: r, s)
    if n != 1:
        sys.exit(f'FAILED: pattern matched {n} times (expected 1): {pat[:70]!r}\nNothing was written.')
open(PATH, 'w').write(s)
print('patched', PATH)
