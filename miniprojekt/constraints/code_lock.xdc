# Miniprojekt -- Kodlås Deluxe (Basys3 / xc7a35tcpg236-1)

################################################
## CLOCK 100 MHz
################################################

set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

create_clock -period 10.000 [get_ports clk]


################################################
## RESET - BTNC
################################################

set_property PACKAGE_PIN U18 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]


################################################
## BUTTONS
################################################

## BTNL
set_property PACKAGE_PIN W19 [get_ports btnl]
set_property IOSTANDARD LVCMOS33 [get_ports btnl]

## BTNR
set_property PACKAGE_PIN T17 [get_ports btnr]
set_property IOSTANDARD LVCMOS33 [get_ports btnr]


################################################
## SWITCHES SW3..SW0
################################################

set_property PACKAGE_PIN V17 [get_ports {sw[0]}]
set_property PACKAGE_PIN V16 [get_ports {sw[1]}]
set_property PACKAGE_PIN W16 [get_ports {sw[2]}]
set_property PACKAGE_PIN W17 [get_ports {sw[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[3]}]


################################################
## LED0
################################################

## LD0 - Lock locked
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]

## LD1 - Lock unlocked
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports led]


################################################
## 7-SEGMENT DISPLAY
################################################

## Segment A
set_property PACKAGE_PIN W7 [get_ports {seg[6]}]

## Segment B
set_property PACKAGE_PIN W6 [get_ports {seg[5]}]

## Segment C
set_property PACKAGE_PIN U8 [get_ports {seg[4]}]

## Segment D
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]

## Segment E
set_property PACKAGE_PIN U5 [get_ports {seg[2]}]

## Segment F
set_property PACKAGE_PIN V5 [get_ports {seg[1]}]

## Segment G
set_property PACKAGE_PIN U7 [get_ports {seg[0]}]

## Decimal point
set_property PACKAGE_PIN V7 [get_ports dp]

## Display anodes
set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports dp]

set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]


################################################
## PIEZO BUZZER - JA1
################################################

set_property PACKAGE_PIN J1 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]
