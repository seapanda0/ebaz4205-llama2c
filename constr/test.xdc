set_property PACKAGE_PIN N18 [get_ports clk_33]
# key1
set_property PACKAGE_PIN G19 [get_ports rst]

set_property PACKAGE_PIN H20 [get_ports led0]
set_property PACKAGE_PIN K18 [get_ports led1]
set_property PACKAGE_PIN J20 [get_ports led2]
set_property PACKAGE_PIN L19 [get_ports led3]

set_property IOSTANDARD LVCMOS33 [get_ports clk_33]
set_property IOSTANDARD LVCMOS33 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports led0]
set_property IOSTANDARD LVCMOS33 [get_ports led1]
set_property IOSTANDARD LVCMOS33 [get_ports led2]
set_property IOSTANDARD LVCMOS33 [get_ports led3]

# 50 MHz input clock: 20 ns period
create_clock -name clk_50 -period 20.000 [get_ports {clk_33}]   