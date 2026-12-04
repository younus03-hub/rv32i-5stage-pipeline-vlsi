#!/usr/bin/env bash
# Mutation test: injects one deliberate bug at a time into a COPY of rtl/ and checks the regression catches it.
# usage: scripts/mutation_test.sh [random_seeds=60]      (a mutant that survives = a hole in the tests)
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
NSEEDS=${1:-60}
MUT=build/mut; mkdir -p "$MUT" out
# id @ file @ python regex (must match once) @ replacement @ description
MUTANTS='
M01@rv32i_forward_unit.sv@if \(ex_mem_reg_write && \(ex_mem_rd != 5.d0\) && \(ex_mem_rd == ex_rs1\)\)@if (1\x27b0)@EX/MEM forwarding to operand A disabled
M02@rv32i_forward_unit.sv@else if \(mem_wb_reg_write && \(mem_wb_rd != 5.d0\) && \(mem_wb_rd == ex_rs2\)\)@else if (1\x27b0)@MEM/WB forwarding to operand B disabled
M03@rv32i_forward_unit.sv@\(ex_mem_rd != 5.d0\) && \(ex_mem_rd == ex_rs2\)@(ex_mem_rd == ex_rs2)@x0 may be forwarded (operand B)
M04@rv32i_hazard_unit.sv@\(\(id_ex_rd == if_id_rs1\) \|\| \(id_ex_rd == if_id_rs2\)\)@(id_ex_rd == if_id_rs1)@load-use stall ignores rs2
M05@rv32i_hazard_unit.sv@id_ex_mem_read &&@1\x27b0 &&@load-use stall removed
M06@rv32i_alu.sv@ALU_SRA:  y = a_s >>> shamt;@ALU_SRA:  y = a >> shamt;@SRA behaves as SRL
M07@rv32i_alu.sv@ALU_SLT:  y = \(a_s < b_s\)@ALU_SLT:  y = (a < b)@SLT compares unsigned
M08@rv32i_alu.sv@ALU_SLTU: y = \(a < b\)@ALU_SLTU: y = (a_s < b_s)@SLTU compares signed
M09@rv32i_imm_gen.sv@assign imm_b = \{\{19\{instr\[31\]\}\}, instr\[31\], instr\[7\],@assign imm_b = {{19{instr[31]}}, instr[31], instr[8],@branch immediate bit mix-up
M10@rv32i_core.sv@3.b100: branch_taken = \(\$signed\(ex_a\) < \$signed\(ex_b_reg\)\);@3\x27b100: branch_taken = (ex_a < ex_b_reg);@BLT unsigned
M11@rv32i_core.sv@3.b111: branch_taken = \(ex_a >= ex_b_reg\);@3\x27b111: branch_taken = ($signed(ex_a) >= $signed(ex_b_reg));@BGEU signed
M12@rv32i_core.sv@\(ex_a \+ id_ex_imm\) & 32.hfffffffe@(ex_a + id_ex_imm)@JALR does not clear bit 0
M13@rv32i_core.sv@ex_mem_pc4 <= \n?\s*id_ex_pc \+ 32.d4;@ex_mem_pc4 <= id_ex_pc;@link address = pc instead of pc+4
M14@rv32i_core.sv@if \(branch_taken && id_ex_valid\) begin pc <= branch_target; if_id_valid\s*\n?\s*<= 1.b0;@if (branch_taken && id_ex_valid) begin pc <= branch_target; if_id_valid <= 1\x27b1;@IF/ID not invalidated on taken branch
M15@rv32i_core.sv@\(mem_wb_rd == if_id_rs1\)\) id_ex_rs1_val <= wb_data;@(1\x27b0)) id_ex_rs1_val <= wb_data;@WB-to-ID bypass removed (rs1)
M16@rv32i_core.sv@\(id_ex_auipc \? id_ex_pc : ex_a\)@(id_ex_auipc ? ex_a : ex_a)@AUIPC ignores pc
M17@rv32i_core.sv@id_ex_lui \? 32.d0 :@1\x27b0 ? 32\x27d0 :@LUI does not zero operand A
M18@rv32i_core.sv@ld_data = \{\{24\{ld_sign_b\}\}, ld_byte\};@ld_data = {24\x27d0, ld_byte};@LB zero-extends
M19@rv32i_core.sv@st_we    = mem_off1 \? 4.b1100 : 4.b0011;@st_we    = mem_off1 ? 4\x27b0011 : 4\x27b1100;@SH lane swapped
M20@rv32i_core.sv@st_wdata = \{4\{st_byte\}\};@st_wdata = ex_mem_rs2_val;@SB data not replicated across lanes
M21@rv32i_core.sv@id_ex_valid <= 1.b0; id_ex_reg_write <= 0; \n?\s*id_ex_mem_write <= 0; id_ex_mem_read <= 0; \n?\s*id_ex_mem_to_reg <= 0;@id_ex_valid <= 1\x27b1; id_ex_reg_write <= 0; id_ex_mem_write <= 0; id_ex_mem_read <= 0; id_ex_mem_to_reg <= 0;@stall bubble marked valid
M22@rv32i_forward_unit.sv@else if \(mem_wb_reg_write && \(mem_wb_rd != 5.d0\) && \(mem_wb_rd == ex_rs1\)\)@if (mem_wb_reg_write && (mem_wb_rd != 5\x27d0) && (mem_wb_rd == ex_rs1))@forwarding priority lost (MEM/WB overrides EX/MEM)
M23@rv32i_core.sv@ex_mem_rs2_val <= ex_b_reg;@ex_mem_rs2_val <= id_ex_rs2_val;@store data not forwarded
M24@rv32i_core.sv@if \(branch_taken && id_ex_valid\) begin@if (branch_taken) begin@branch in a bubble is allowed to redirect the pc
M25@rv32i_regfile.sv@else if \(we && \(waddr != 5.d0\)\)@else if (we)@x0 can be written
M26@rv32i_core.sv@\? st_we : 4.b0000;@? st_we : 4\x27b0000; // m@CONTROL: comment-only change, equivalent mutant, expected to survive
M27@rv32i_core.sv@assign dmem_we = \(ex_mem_mem_write && \n?\s*ex_mem_valid\)@assign dmem_we = (ex_mem_mem_write && 1\x27b1)@store enable ignores instruction valid
'
# Mutants that cannot be detected by any test (equivalent under the current design):
#  M24/M27: the '&& id_ex_valid' / '&& ex_mem_valid' gating is redundant, because flush and stall already clear the
#  control bits of bubbles. M26 is a comment-only control that proves the harness does not flag everything.
EXPECTED_SURVIVORS=" M24 M26 M27 "
killed=0; survived=0; unexpected=0; total=0
while IFS='@' read -r id file pat rep desc; do
  [ -z "$id" ] && continue
  total=$((total+1))
  rm -rf "$MUT/rtl"; cp -r rtl "$MUT/rtl"
  if ! python3 - "$MUT/rtl/$file" "$pat" "$rep" <<'PY'
import re, sys
path, pat, rep = sys.argv[1], sys.argv[2], sys.argv[3].replace('\\x27', "'")
s = open(path).read()
s2, n = re.subn(pat, lambda m: rep, s)
if n != 1: sys.exit(f'mutant pattern matched {n} times')
open(path, 'w').write(s2)
PY
  then echo "[$id] SKIPPED (pattern did not match exactly once): $desc"; total=$((total-1)); continue; fi
  how=""
  if ! RTL_DIR=$MUT/rtl scripts/run_directed.sh > "$MUT/$id.directed.txt" 2>&1; then
     how="directed: $(grep -c '^\[FAIL\]' "$MUT/$id.directed.txt") test(s)"
  elif ! GENFLAGS=--subword RTL_DIR=$MUT/rtl scripts/run_random.sh 1 "$NSEEDS" 60 > "$MUT/$id.random.txt" 2>&1; then
     how="random: $(grep -c '^\[FAIL\]' "$MUT/$id.random.txt") seed(s)"
  fi
  if [ -n "$how" ] && ! grep -q "^Summary:" "$MUT/$id.directed.txt"; then
    echo "[$id] INVALID (mutant does not compile) - $desc"; total=$((total-1)); continue; fi
  if [ -n "$how" ]; then killed=$((killed+1)); echo "[$id] KILLED   ($how) - $desc"
  else survived=$((survived+1))
       if [[ "$EXPECTED_SURVIVORS" == *" $id "* ]]; then echo "[$id] SURVIVED (expected, equivalent) - $desc"
       else unexpected=$((unexpected+1)); echo "[$id] SURVIVED  <-- hole in the tests - $desc"; fi; fi
done <<< "$MUTANTS"
echo "Mutation result: $killed killed, $survived survived ($unexpected unexpected), of $total mutants"
rm -rf "$MUT/rtl"
[ "$unexpected" -eq 0 ]
