# ============================================================================
#  Miniprojekt: Kodlås Deluxe (code_lock)
#  Reuses the shared openXC7 build rules (../openXC7.mk) and the Basys3 /
#  Artix-7 configuration.
#
#  make sim      -> analyze src/ and run every tb_*.vhd testbench with GHDL
#  make          -> full FPGA build (synth -> nextpnr -> bitstream)
#  make clean    -> remove generated artifacts
#
#  Run from the parent directory (fpga-projects/), same as the other labs:
#    cd fpga-projects && make -C basys3_miniprojekt sim
# ============================================================================

PROJECT = code_lock
TOP    = code_lock
TOP_MODULE = code_lock
TOP_VERILOG = build/$(PROJECT)_synth.v

FAMILY = artix7
PART = xc7a35tcpg236-1
BOARD = basys3

CHIPDB = ../chipdb
XDC = constraints/$(PROJECT).xdc

include ../openXC7.mk

# All VHDL sources in src/ are analyzed together so that component
# dependencies (structural VHDL) resolve in the correct order.
SRC := $(wildcard src/*.vhd)
# Each tb_*.vhd is an independent testbench; its entity name must match the
# file stem (tb_<name>).
SIM_TBS := $(patsubst tb/%.vhd,%,$(wildcard tb/*.vhd))
# Analyze the top module last so structural component references resolve in a
# single pass; the remaining files need no order among themselves.
ANALYZE := $(filter-out src/$(TOP_MODULE).vhd,$(SRC)) src/$(TOP_MODULE).vhd
ANALYZE_CP := $(foreach f,$(ANALYZE),../$(f))

.PHONY: all sim clean $(SIM_TBS)
all: $(PROJECT).bit

# Synthesize the VHDL design to Verilog with GHDL, then let Yosys build the JSON.
build/$(PROJECT)_synth.v: $(SRC)
	mkdir -p build
	cd build && ghdl -a --std=08 $(ANALYZE_CP) && \
	  ghdl --synth --std=08 --out=verilog $(TOP_MODULE) > $(PROJECT)_synth.v

# Simulation: analyze all sources, then for every testbench analyze, elaborate
# and run it.  stop-time is generous; self-terminating testbenches stop early.
sim:
	@mkdir -p build
	cd build && ghdl -a --std=08 $(ANALYZE_CP)
	@if [ -n "$(SIM_TBS)" ]; then \
		cd build && for tb in $(SIM_TBS); do \
			echo "=== sim $$tb ==="; \
			ghdl -a --std=08 ../tb/$$tb.vhd && \
			ghdl -e --std=08 $$tb && \
			ghdl -r --std=08 $$tb --stop-time=20000ns --vcd=sim_$$tb.vcd --assert-level=error || exit 1; \
		done; \
	else \
		echo "No testbench in tb/; only analyzed src/ (entity/architecture checks)."; \
	fi

clean:
	rm -rf build/ $(PROJECT).bit
