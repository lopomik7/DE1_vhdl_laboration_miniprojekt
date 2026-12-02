# Miniprojekt -- Kodlås Deluxe (Basys3 / xc7a35tcpg236-1)
# Knappar aktiva höga (pull-up mot VCC). Anoder aktiva låga.

# ------------------------------------------------
# KLOCKA
# ------------------------------------------------

set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]


# ------------------------------------------------
# KNAPPAR
# BTNL = lås
# BTNR = mata in siffra
# ------------------------------------------------

set_property PACKAGE_PIN W19 [get_ports btn_lock]
set_property IOSTANDARD LVCMOS33 [get_ports btn_lock]

set_property PACKAGE_PIN T17 [get_ports btn_enter]
set_property IOSTANDARD LVCMOS33 [get_ports btn_enter]


# ------------------------------------------------
# SWITCHAR SW3..SW0
# ------------------------------------------------

set_property PACKAGE_PIN V17 [get_ports {sw[0]}]
set_property PACKAGE_PIN V16 [get_ports {sw[1]}]
set_property PACKAGE_PIN W16 [get_ports {sw[2]}]
set_property PACKAGE_PIN W17 [get_ports {sw[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[3]}]


# ------------------------------------------------
# LED-INDIKERING
# LD0 = låst
# LD1 = öppet
# ------------------------------------------------

set_property PACKAGE_PIN U16 [get_ports locked_led]
set_property IOSTANDARD LVCMOS33 [get_ports locked_led]

set_property PACKAGE_PIN E19 [get_ports unlocked_led]
set_property IOSTANDARD LVCMOS33 [get_ports unlocked_led]


# ------------------------------------------------
# 7-SEGMENTSDISPLAY
# ANODER (aktiva låga)
# ------------------------------------------------

set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]


# ------------------------------------------------
# 7-SEGMENTSDISPLAY
# SEGMENT
# sseg[0] = a
# sseg[1] = b
# sseg[2] = c
# sseg[3] = d
# sseg[4] = e
# sseg[5] = f
# sseg[6] = g
# ------------------------------------------------

set_property PACKAGE_PIN W7 [get_ports {sseg[0]}]
set_property PACKAGE_PIN W6 [get_ports {sseg[1]}]
set_property PACKAGE_PIN U8 [get_ports {sseg[2]}]
set_property PACKAGE_PIN V8 [get_ports {sseg[3]}]
set_property PACKAGE_PIN U5 [get_ports {sseg[4]}]
set_property PACKAGE_PIN V5 [get_ports {sseg[5]}]
set_property PACKAGE_PIN U7 [get_ports {sseg[6]}]

set_property IOSTANDARD LVCMOS33 [get_ports {sseg[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sseg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sseg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sseg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sseg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sseg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sseg[6]}]


# ------------------------------------------------
# PIEZO-SUMMER
# JA10 = G3 (signal)
# JA11 = GND (fysisk anslutning)
# ------------------------------------------------

set_property PACKAGE_PIN G3 [get_ports buzz]
set_property IOSTANDARD LVCMOS33 [get_ports buzz]
