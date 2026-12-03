TOP=tb_rv32i_core
RTL=$(wildcard rtl/*.sv)
TB=tb/tb_rv32i_core.sv
BUILD=build

.PHONY: sim lint clean

sim:
	mkdir -p $(BUILD)
	iverilog -g2012 -s $(TOP) -o $(BUILD)/simv $(RTL) $(TB)
	vvp $(BUILD)/simv

lint:
	verilator --lint-only -Wall -Wno-fatal -Irtl $(RTL)

clean:
	rm -rf $(BUILD)

RUN   ?= $(lastword $(sort $(wildcard designs/rv32i/runs/RUN_*)))
CELLS ?= $(dir $(firstword $(shell find $(HOME)/.volare -path "*sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v")))

.PHONY: gls
gls:
	iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY=\#0 -o gl.vvp tb/tb_rv32i_core_gls.sv rtl/rv32i_mem_model.sv $(RUN)/final/nl/rv32i_core.nl.v $(CELLS)/primitives.v $(CELLS)/sky130_fd_sc_hd.v
	vvp gl.vvp
