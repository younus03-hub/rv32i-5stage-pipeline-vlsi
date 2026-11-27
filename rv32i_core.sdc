# Starting-point ASIC timing constraints.
# Replace the clock period and I/O delays for the target technology.

create_clock -name clk -period 10.000 [get_ports clk]

set_input_delay  2.0 -clock clk [get_ports rst_n]
set_output_delay 2.0 -clock clk [get_ports imem_addr]
set_output_delay 2.0 -clock clk [get_ports dmem_addr]
set_output_delay 2.0 -clock clk [get_ports dmem_wdata]
set_output_delay 2.0 -clock clk [get_ports dmem_we]
set_output_delay 2.0 -clock clk [get_ports dmem_re]

# Reset is asynchronous in the RTL.
set_false_path -from [get_ports rst_n]
