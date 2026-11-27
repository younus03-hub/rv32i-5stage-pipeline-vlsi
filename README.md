# RV32I 5-Stage Pipelined RISC-V CPU

An intermediate-to-advanced RTL/VLSI project implementing a synthesizable 32-bit RV32I-style RISC-V processor with:

- 5-stage pipeline: IF, ID, EX, MEM, WB
- Register file with x0 hardwired to zero
- ALU, branch/jump support, load/store support
- Data forwarding from EX/MEM and MEM/WB
- Load-use hazard detection and one-cycle stall
- Branch/jump pipeline flushing
- Separate instruction/data memory interfaces
- Parameterized memory depth
- SystemVerilog assertions for key pipeline invariants
- Icarus Verilog simulation flow
- Verilator lint target
- GitHub Actions CI

## Architecture

```text
PC -> IF -> IF/ID -> ID -> ID/EX -> EX -> EX/MEM -> MEM -> MEM/WB -> WB
                    ^                    |                    |
                    |                    +-- forwarding -------+
                    +-- hazard detection / stall
```

## Repository layout

```text
rtl/
  rv32i_core.sv
  rv32i_alu.sv
  rv32i_regfile.sv
  rv32i_decoder.sv
  rv32i_imm_gen.sv
  rv32i_hazard_unit.sv
  rv32i_forward_unit.sv
  rv32i_mem_model.sv

tb/
  tb_rv32i_core.sv

sim/
  program.hex

scripts/
  run_iverilog.sh
  run_verilator.sh

constraints/
  rv32i_core.sdc

docs/
  architecture.md
  verification_plan.md

.github/workflows/
  ci.yml
```

## Quick start

### Icarus Verilog

```bash
chmod +x scripts/*.sh
./scripts/run_iverilog.sh
```

Expected result:

```text
PASS: RV32I pipeline smoke test
```

### Verilator

If Verilator is installed:

```bash
./scripts/run_verilator.sh
```

### Make

```bash
make sim
make lint
make clean
```

## Synthesis

The RTL is intended to be synthesizable. The included SDC is a starting-point constraint file; replace clock and I/O constraints with the values for your target technology/FPGA/ASIC flow.

Typical ASIC flow:

```text
RTL
 -> lint
 -> simulation
 -> synthesis
 -> STA
 -> floorplan
 -> placement
 -> CTS
 -> routing
 -> signoff
```

Recommended tools:
- Icarus Verilog / Verilator for simulation and lint
- Yosys for an open-source synthesis experiment
- OpenROAD for an open-source physical-design experiment
- Commercial alternatives: Synopsys / Cadence / Siemens flows

## Project goals

This project is deliberately structured as a portfolio-grade RTL project rather than a single HDL file. Extend it with:

1. CSR/interrupt support
2. RV32M multiply/divide extension
3. AXI4-Lite or APB peripheral interface
4. Branch predictor
5. Instruction/data caches
6. Formal verification
7. Power/performance/area comparison
8. ASIC synthesis and timing reports

## License

MIT. See LICENSE.
