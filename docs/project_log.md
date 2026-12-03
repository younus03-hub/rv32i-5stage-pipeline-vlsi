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

### Step 4.1 (2026-12-03)
- Goal: Hazard test suite
- Result: 15/15 directed tests pass, model agrees with hand-derived expectations
- Evidence: evidence/p4_hazard/
- Commit: a4f2377

### Step 1.2 (2026-12-03)
- Goal: Baseline metrics captured
- Result: final_check2: 20,926 instances, 131,659 um2, 6.866 mW, worst setup +3.612 ns (max_ss_100C_1v60), worst hold +0.105 ns (min_ff_n40C_1v95), DRC/LVS/antenna 0. REPORT.md figures are from the earlier run RUN_2026-11-29_19-26-56
- Evidence: evidence/p1_baseline/metrics_final_check2.json
- Commit: 6319560

