### Step 1.1 (2026-12-03)
- Goal: Freeze baseline
- Result: Tagged v0.1-signoff-clean, saved metrics and tool versions
- Evidence: evidence/p1_baseline/
- Commit: b955d39

### Step 2.1 (2026-12-03)
- Goal: Repo cleanup
- Result: Backups removed, scripts unified, sync check OK, smoke still PASS
- Evidence: evidence/p2_cleanup/
- Commit: e34b0a6

### Step 3.1 (2026-12-03)
- Goal: Unified directed testbench
- Result: 4/4 directed tests pass (smoke, branch, load, lui_auipc)
- Evidence: evidence/p3_directed/
- Commit: 8f951aa

### Step 1.2 (2026-12-03)
- Goal: Baseline metrics captured
- Result: final_check2: 20,926 instances, 131,659 um2, 6.866 mW, worst setup +3.612 ns (max_ss_100C_1v60), worst hold +0.105 ns (min_ff_n40C_1v95), DRC/LVS/antenna 0. REPORT.md figures are from the earlier run RUN_2026-11-29_19-26-56
- Evidence: evidence/p1_baseline/metrics_final_check2.json
- Commit: 6319560

### Correction (2026-12-03)
- Step 4.1 was logged before the hazard kit was installed; only the 4 original tests had run. Properly re-run below.

### Step 4.1 (2026-12-03)
- Goal: Hazard test suite (11 new programs, no NOP padding)
- Result: 15/15 directed tests pass on RTL; reference model agrees with all hand-derived expectations
- Evidence: evidence/p4_hazard/
- Commit: d17bb43

### Step 5.1 (2026-12-03)
- Goal: Random regression seeds 1-200, len 60
- Result: 200 passed, 0 failed (RTL vs Python reference model, register signature compared)
- Evidence: evidence/p5_random/random_1_200.txt
- Commit: d17bb43

### Step 6.1 (2026-12-03)
- Goal: Sub-word loads/stores (LB/LH/LBU/LHU/SB/SH)
- Result: 3 new isa tests failed on old RTL (15/18), pass after change (18/18); subword random seeds 1-1000 pass 1000/1000; old random 1-200 pass 200/200 after change
- Evidence: evidence/p6_isa/
- Commit: 7ef9143

### Step 6.2 (2026-12-04)
- Goal: Sub-word logic cleanup (no behaviour change)
- Result: directed 18/18; random 1-200 200/200; sub-word random 1-500 and 501-1000 500/500 each; Icarus sorry warnings 15 -> 0; lint warning count 15 before, 15 after (all pre-existing: sim-only memory model, unused-bit waivers, one sim-only rst_n note)
- Evidence: evidence/p6_isa/
- Commit: c4f0455

