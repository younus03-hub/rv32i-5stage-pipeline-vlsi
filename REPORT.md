RV32I 5-Stage Pipelined Processor: RTL-to-GDS Report
A 32-bit RISC-V (RV32I) processor with a classic 5-stage pipeline, taken from RTL through synthesis, place and route, and physical signoff using the open-source OpenLane 2 flow on the SkyWater sky130 process.

All numbers come from the final run's metrics.json and designs/rv32i/config.json. Maximum frequencies are estimates derived from worst setup slack (period minus slack), not separately timed runs.

1. Overview
Item	Value
ISA	RV32I (base integer)
Microarchitecture	5-stage pipeline: IF, ID, EX, MEM, WB
Hazard handling	Forwarding unit and hazard (stall) unit
RTL language	SystemVerilog
Flow	OpenLane 2.3.10 (dockerized)
Process / library	sky130A, sky130_fd_sc_hd
Top module	rv32i_core
Final run	RUN_2026-11-29_19-26-56
2. Architecture
The core is split into small modules, one per function:

rv32i_core: top level, pipeline registers and stage wiring
rv32i_decoder: instruction decode and control signals
rv32i_imm_gen: immediate generation
rv32i_regfile: 32 x 32-bit register file (x0 hardwired to zero)
rv32i_alu: arithmetic and logic unit
rv32i_forward_unit: EX/MEM and MEM/WB forwarding
rv32i_hazard_unit: load-use stall and control hazard handling
rv32i_mem_model: behavioural instruction/data memory used only in simulation (not part of the synthesized core)
Instruction and data memory are external to the core; the core exposes imem_addr/imem_rdata and dmem_addr/dmem_wdata/dmem_we/dmem_re/dmem_rdata ports.

3. Verification
3.1 RTL simulation (Verilator)
A directed smoke test (tb/tb_rv32i_core.sv, program in sim/program.hex) exercises ADDI, ADD, SUB and stores. Expected results, all checked by the testbench:

Check	Expected
x1 (ADDI)	42
ADD result	106
SUB result	22
x0	stays 0
dmem[16..19]	42, 50, 106, 22
Result: PASS (PASS: RV32I pipeline smoke test).

3.2 Gate-level simulation (post-layout netlist)
The final netlist (final/nl/rv32i_core.nl.v) was simulated against the sky130 standard-cell Verilog models with Icarus Verilog (Verilator cannot parse the sky130 UDP primitives). A port-only testbench (tb/tb_rv32i_core_gls.sv) was used because the synthesized netlist has no internal signal names such as dut.rf.regs.

The store trace (address, data, byte-enable) and the final memory contents were compared against the RTL run:

Store	Address	Data
1	0x00000040	0x0000002a
2	0x00000044	0x00000032
3	0x00000048	0x0000006a
4	0x0000004c	0x00000016
Result: gate-level output matches RTL exactly, with no X values and final dmem[16..19] = 42, 50, 106, 22.

Scope note: this used zero-delay functional cell models, so it demonstrates logical equivalence of the layout netlist for the tested program. It is not SDF back-annotated timing simulation. Timing correctness is covered by static timing analysis (section 4.3). The test program is a smoke test and does not yet cover loads, branches, JAL/JALR or all hazard cases.

4. Physical Implementation Results
4.1 Area and power
Metric	Value
Standard-cell instance count	20,375
Instance area	129,031 um^2
Total power	8.22 mW
Target clock period	32 ns (31.25 MHz)
Estimated max frequency (worst corner, max_ss_100C_1v60)	approx. 31.9 MHz (1 / (32 ns - 0.629 ns))
Estimated max frequency (typical corner, nom_tt_025C_1v80)	approx. 65 MHz (1 / (32 ns - 16.790 ns))
4.2 Physical signoff
Check	Result
Route DRC	0 violations (6868, 3484, 2983, 335, 52, 0 over six repair iterations)
Magic DRC	0
KLayout DRC	0
LVS device difference	0
Antenna violations	0 nets, 0 pins
4.3 Timing (multi-corner STA)
Corner	Setup worst slack (ns)	Hold worst slack (ns)
nom_tt_025C_1v80	16.790	0.322
nom_ss_100C_1v60	1.352	0.878
nom_ff_n40C_1v95	22.499	0.112
min_tt_025C_1v80	17.194	0.317
min_ss_100C_1v60	2.066	0.869
min_ff_n40C_1v95	22.766	0.109
max_tt_025C_1v80	16.394	0.326
max_ss_100C_1v60	0.629	0.885
max_ff_n40C_1v95	22.235	0.114
Overall worst-case setup slack is +0.629 ns (max_ss_100C_1v60) and worst-case hold slack is +0.109 ns (min_ff_n40C_1v95). Timing is met in all nine corners. The slow corner has little setup margin, so the clock period cannot be tightened much further without further optimization.

4.4 Layout
Add screenshots here (docs/layout_full.png, docs/layout_zoom.png):

![Full layout](docs/layout_full.png)
![Zoomed standard cells](docs/layout_zoom.png)
The layout shows a regular power grid (vertical and horizontal straps on the upper metals), standard-cell rows with tap cells, and I/O pins on the die boundary.

5. Reproducing the Results
# Run the flow
openlane --dockerized designs/rv32i/config.json

# View the layout
openlane --dockerized --last-run --flow OpenInKLayout designs/rv32i/config.json

# RTL simulation
./run_verilator.sh

# Gate-level simulation (Icarus)
V=$PDK/libs.ref/sky130_fd_sc_hd/verilog
iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY='#0' -s tb_rv32i_core -o gls.vvp \
  $V/primitives.v $V/sky130_fd_sc_hd.v \
  $RUN/final/nl/rv32i_core.nl.v rtl/rv32i_mem_model.sv tb/tb_rv32i_core_gls.sv
vvp gls.vvp
6. Limitations and Future Work
Broaden the test suite: loads/stores of all widths, branches, JAL/JALR, LUI/AUIPC, back-to-back and load-use hazards.
Run SDF-annotated gate-level simulation for timing-aware verification.
Explore timing/area trade-offs (for example synthesis strategy and placement density), since worst-case setup slack at the slow corner is only 0.629 ns.
Add RISC-V compliance tests.
7. Collecting the numbers
Run this from the project root to print every metric used above for the final run:

RUN=designs/rv32i/runs/RUN_2026-11-29_19-26-56
grep -E "design__instance__count\"|design__instance__area\"|power__total|timing__(setup|hold)__ws|drc_error|drc_errors|lvs_device|antenna__violating|antenna_violating" \
  $RUN/final/metrics.json
