# Uppgift 13 -- Fördröjd version av sex-tillstånds-FSM
# (Basys3 / Artix-7 xc7a35tcpg236-1)
#
# Klocka: 100 MHz-oscillatern W5.
# go och utsignalen z har kopplats till faktiska kortpinnar ur den
# officiella Basys3-master-XDC:n.

## KLOCKA 100 MHz
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -name sys_clk -period 10.000 [get_ports clk]

## go = BTNC
set_property PACKAGE_PIN U18 [get_ports go]
set_property IOSTANDARD LVCMOS33 [get_ports go]

## reset = SW0
set_property PACKAGE_PIN V17 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## z = expansionsport
set_property PACKAGE_PIN U16 [get_ports z]
set_property IOSTANDARD LVCMOS33 [get_ports z]
