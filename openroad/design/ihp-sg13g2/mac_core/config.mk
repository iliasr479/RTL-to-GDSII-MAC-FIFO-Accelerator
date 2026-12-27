# =====================================================================
# mac_core : Cadence-flow MAC RTL (W/ACC_W/SIGNED), core only (no pads)
# Used for the 8/16/32-bit constraint sweeps on IHP SG13G2 130 nm.
# Override from the command line, e.g.
#   make DESIGN_CONFIG=./designs/ihp-sg13g2/mac_core/config.mk MAC_W=32 FLOW_VARIANT=w32
# =====================================================================
export DESIGN_NICKNAME = mac_core
export DESIGN_NAME     = mac_unit
export PLATFORM        = ihp-sg13g2

export VERILOG_FILES = $(DESIGN_HOME)/src/mac_core/mac_unit.v
export SDC_FILE     ?= $(DESIGN_HOME)/$(PLATFORM)/mac_core/constraint.sdc

# --- same parameters as the Cadence flow: ACC_W = 2*W + 8, signed ---
MAC_W ?= 16
MAC_ACC_W := $(shell echo $$((2*$(MAC_W)+8)))
export VERILOG_TOP_PARAMS = W $(MAC_W) ACC_W $(MAC_ACC_W) SIGNED 1

# --- slow corner, like Cadence slow_vdd1v0 (worst-case PVT) ---
export LIB_FILES = $(SLOW_LIB_FILES)

# --- Yosys/ABC strategy: default = speed; sweep passes ABC_AREA=1 for area ---

# --- floorplan / placement (core only, pins placed by the tool) ---
export CORE_UTILIZATION       ?= 40
export PLACE_DENSITY_LB_ADDON ?= 0.20
export TNS_END_PERCENT         = 100

export FLOW_VARIANT ?= w$(MAC_W)
