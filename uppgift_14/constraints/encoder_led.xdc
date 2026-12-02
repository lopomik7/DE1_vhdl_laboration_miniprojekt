# ============================================================
# Uppgift 14 - Rotary Encoder och svepande LED-monster
# Basys3 FPGA
#
# Rotary Encoder:
# A -> JA1 (J1)
# B -> JA2 (L2)
# C -> GND
#
# Interna pull-up-motstand aktiveras for A och B.
# Basys3 har 16 inbyggda lysdioder LD0-LD15.
# ============================================================


## KLOCKA 100 MHz

set_property -dict { PACKAGE_PIN W5 IOSTANDARD LVCMOS33 } [get_ports clk]

# 100 MHz = 10 ns period
create_clock -period 10.000 [get_ports clk]


## RESET (SW0)

set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports reset]


## ROTARY ENCODER (PMOD JA)

# Signal A -> JA1 (J1)
set_property -dict { PACKAGE_PIN J1 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports enc_a]

# Signal B -> JA2 (L2)
set_property -dict { PACKAGE_PIN L2 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports enc_b]


## LEDS[15..0] - BASYS3 INBYGGDA LYSDIODER

# LD0-LD7

set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports {LEDs[0]}]
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 } [get_ports {LEDs[1]}]
set_property -dict { PACKAGE_PIN U19 IOSTANDARD LVCMOS33 } [get_ports {LEDs[2]}]
set_property -dict { PACKAGE_PIN V19 IOSTANDARD LVCMOS33 } [get_ports {LEDs[3]}]
set_property -dict { PACKAGE_PIN W18 IOSTANDARD LVCMOS33 } [get_ports {LEDs[4]}]
set_property -dict { PACKAGE_PIN U15 IOSTANDARD LVCMOS33 } [get_ports {LEDs[5]}]
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports {LEDs[6]}]
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports {LEDs[7]}]

# LD8-LD15

set_property -dict { PACKAGE_PIN V13 IOSTANDARD LVCMOS33 } [get_ports {LEDs[8]}]
set_property -dict { PACKAGE_PIN V3  IOSTANDARD LVCMOS33 } [get_ports {LEDs[9]}]
set_property -dict { PACKAGE_PIN W3  IOSTANDARD LVCMOS33 } [get_ports {LEDs[10]}]
set_property -dict { PACKAGE_PIN U3  IOSTANDARD LVCMOS33 } [get_ports {LEDs[11]}]
set_property -dict { PACKAGE_PIN P3  IOSTANDARD LVCMOS33 } [get_ports {LEDs[12]}]
set_property -dict { PACKAGE_PIN N3  IOSTANDARD LVCMOS33 } [get_ports {LEDs[13]}]
set_property -dict { PACKAGE_PIN P1  IOSTANDARD LVCMOS33 } [get_ports {LEDs[14]}]
set_property -dict { PACKAGE_PIN L1  IOSTANDARD LVCMOS33 } [get_ports {LEDs[15]}]
