| ID | Symptom | Root cause | Fix | Test that catches it |
|---|---|---|---|---|
| G4 | Loads other than LW returned the whole word; SB/SH wrote nothing | Core stored only a word-enable (funct3 == 010) and passed dmem_rdata straight to MEM/WB | Added ex_mem_funct3, byte-lane store enables with data replication, load lane select with sign/zero extension in MEM stage (commit: see log step 6.1) | isa_sb_sh, isa_lb_lh, isa_subword_hazard (failed before, pass after) |
