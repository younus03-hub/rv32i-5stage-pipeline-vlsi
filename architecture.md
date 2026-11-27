# Architecture Notes

## Pipeline

The core uses five logical stages:

1. IF: program counter and instruction fetch
2. ID: decode, register-file read and immediate generation
3. EX: ALU operation, branch decision and address generation
4. MEM: load/store access
5. WB: register-file writeback

## Hazard handling

### ALU hazards

The forwarding unit selects:
- `00`: register-file value
- `10`: EX/MEM result
- `01`: MEM/WB result

### Load-use hazard

A load result is not available early enough for the immediately following instruction. The hazard unit inserts one bubble when:

```text
ID/EX.MemRead && ID/EX.Rd == IF/ID.Rs1/Rs2
```

### Control hazard

Taken branches and jumps flush the younger instructions and redirect the PC.

## VLSI extensions

For a stronger ASIC portfolio project, add:
- clock-gating strategy
- scan-friendly sequential partitioning
- DFT notes
- synthesis reports
- STA at multiple corners
- area/power reports
- floorplan screenshots
- congestion analysis
