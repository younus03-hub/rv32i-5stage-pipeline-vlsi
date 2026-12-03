#!/usr/bin/env python3
"""Phase 6 cleanup: rewrites the sub-word load/store logic in rtl/rv32i_core.sv so it has no
constant bit-selects inside always_comb blocks (Icarus warns 'constant selects in always_*
processes are not currently supported'). Behaviour is unchanged. Must match exactly once."""
import re, sys

CLEAN = '''// ---- Phase 6: sub-word loads/stores (MEM stage) ----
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

'''

def main():
    path = 'rtl/rv32i_core.sv'
    s = open(path).read()
    pat = r"// ---- Phase 6: sub-word loads/stores \(MEM stage\) ----.*?\n    end\n\n(?=`ifndef SYNTHESIS\n    // Misaligned)"
    s, n = re.subn(pat, lambda m: CLEAN, s, flags=re.S)
    if n != 1:
        sys.exit(f'FAILED: pattern matched {n} times (expected 1). Nothing was written.')
    open(path, 'w').write(s)
    print('patched', path)

if __name__ == '__main__':
    main()
