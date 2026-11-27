# AI prompts for developing the repository

## 1. Architecture review

You are a senior RTL/VLSI architect. Review this RV32I 5-stage pipeline project for functional correctness, synthesizability, timing risks, and CDC/reset issues. Do not rewrite everything at once. List issues by severity and propose targeted fixes.

## 2. Verification

Act as a senior verification engineer. Create a SystemVerilog self-checking testbench for the RV32I pipeline. Add directed tests for forwarding, load-use hazards, branches, jumps, loads/stores, and x0 behavior. Include functional coverage and useful assertions.

## 3. Synthesis

Act as an ASIC synthesis engineer. Create a Yosys synthesis script for this repository, identify the top module and clock, and generate area/timing reports. Explain which RTL structures are likely to dominate area and critical path.

## 4. Physical design

Act as a physical-design engineer. Convert the synthesized design into an OpenROAD-compatible flow. Define die/core utilization, placement, CTS, routing, and timing reports. Explain each stage and identify congestion/timing risks.

## 5. Optimization

Act as a PPA optimization engineer. Analyze this CPU for power, performance, and area. Propose at least five RTL-level optimizations, but preserve architectural behavior. For every optimization, explain the expected PPA tradeoff and verification impact.

## 6. Resume/project documentation

Create a concise engineering project summary describing architecture, hazard handling, verification, synthesis, timing, and PPA results. Do not invent measured results; use placeholders until actual tool reports are available.
