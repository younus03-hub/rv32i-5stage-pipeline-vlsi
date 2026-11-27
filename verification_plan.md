# Verification Plan

## Smoke tests

- ADD/SUB
- immediate ALU instructions
- load/store
- forwarding
- load-use stall
- BEQ/BNE/BLT/BGE/BLTU/BGEU
- JAL/JALR
- x0 immutability

## Coverage targets

Track:
- opcode coverage
- funct3/funct7 combinations
- branch outcomes
- forwarding selections
- stall events
- memory read/write events
- reset behavior

## Next verification step

Replace the directed smoke test with a self-checking constrained-random testbench and a reference RV32I model.
