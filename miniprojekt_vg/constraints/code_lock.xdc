# ============================================================
# Kodlas Deluxe Deluxe - Basys3
# FPGA: xc7a35tcpg236-1
# ============================================================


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
## LOCK BUTTON - BTNL
################################################

set_property PACKAGE_PIN W19 [get_ports btnl]
set_property IOSTANDARD LVCMOS33 [get_ports btnl]


################################################
## ROTARY ENCODER - PMOD JA
################################################

## Encoder A
set_property PACKAGE_PIN J1 [get_ports enc_A]
set_property IOSTANDARD LVCMOS33 [get_ports enc_A]

## Encoder B
set_property PACKAGE_PIN L2 [get_ports enc_B]
set_property IOSTANDARD LVCMOS33 [get_ports enc_B]

## Encoder push button (SW)
set_property PACKAGE_PIN J2 [get_ports enc_btn]
set_property IOSTANDARD LVCMOS33 [get_ports enc_btn]


################################################
## LEDS
################################################

## LD0 - LOCKED
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]

## LD1 - UNLOCKED
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]


################################################
## 7-SEGMENT DISPLAY
################################################

## Segment A
set_property PACKAGE_PIN W7 [get_ports {seg[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]

## Segment B
set_property PACKAGE_PIN W6 [get_ports {seg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]

## Segment C
set_property PACKAGE_PIN U8 [get_ports {seg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]

## Segment D
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]

## Segment E
set_property PACKAGE_PIN U5 [get_ports {seg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]

## Segment F
set_property PACKAGE_PIN V5 [get_ports {seg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]

## Segment G
set_property PACKAGE_PIN U7 [get_ports {seg[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]


################################################
## DECIMAL POINT
################################################

set_property PACKAGE_PIN V7 [get_ports dp]
set_property IOSTANDARD LVCMOS33 [get_ports dp]


################################################
## DISPLAY ANODES
################################################

set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]

set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]

set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]

set_property PACKAGE_PIN W4 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]


################################################
## PIEZO BUZZER - PMOD JA
################################################

set_property PACKAGE_PIN G2 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]
