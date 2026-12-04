PROJECT = encoder_led_top
TOP = encoder_led_top
TOP_MODULE = encoder_led_top
TOP_VERILOG = build/$(PROJECT)_synth.v

FAMILY = artix7
PART = xc7a35tcpg236-1
BOARD = basys3

CHIPDB = ../chipdb
XDC = constraints/$(PROJECT).xdc

include ../openXC7.mk

SRC := $(wildcard src/*.vhd)
SIM_TBS := $(patsubst tb/%.vhd,%,$(wildcard tb/*.vhd))
ANALYZE := $(filter-out src/$(TOP_MODULE).vhd,$(SRC)) src/$(TOP_MODULE).vhd
ANALYZE_CP := $(foreach f,$(ANALYZE),../$(f))

.PHONY: all sim clean $(SIM_TBS)
all: $(PROJECT).bit

build/$(PROJECT)_synth.v: $(SRC)
	mkdir -p build
	cd build && ghdl -a --std=08 $(ANALYZE_CP) && \
	  ghdl --synth --std=08 --out=verilog ../src/*.vhd -e $(TOP_MODULE) > $(PROJECT)_synth.v

sim:
	@mkdir -p build
	cd build && ghdl -a --std=08 $(ANALYZE_CP)
	@if [ -n "$(SIM_TBS)" ]; then \
		cd build && for tb in $(SIM_TBS); do \
			echo "=== sim $$tb ==="; \
			ghdl -a --std=08 ../tb/$$tb.vhd && \
			ghdl -e --std=08 $$tb && \
			ghdl -r --std=08 $$tb --stop-time=2ms --vcd=sim_$$tb.vcd --assert-level=error || exit 1; \
		done; \
	else \
		echo "No testbench found."; \
	fi
