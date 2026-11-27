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
