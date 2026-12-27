# =====================================================================
# mac_pads16 : Cadence-flow 16-bit MAC RTL inside an IHP SG13G2 pad ring
# (replaces the earlier 8-bit N/G "mac_3" design). Same timing targets as
# Cadence: 100 MHz, 2.0 ns input delay, 0.1 ns output delay. Slow corner.
# Floorplan/PDN/pad style taken from the co-author's mac_2/mac_3 setup.
# =====================================================================
export DESIGN_NICKNAME = mac_pads16
export DESIGN_NAME     = mac_unit_top_pads16
export PLATFORM        = ihp-sg13g2

export VERILOG_FILES = $(DESIGN_HOME)/src/mac_pads16/mac_unit_top_pads16.v \
                       $(DESIGN_HOME)/src/mac_pads16/mac_unit.v
export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/mac_pads16/constraint.sdc

export LIB_FILES = $(SLOW_LIB_FILES)

export FOOTPRINT_TCL = $(DESIGN_HOME)/$(PLATFORM)/mac_pads16/pad.tcl
# PDN: IHP platform default (platforms/ihp-sg13g2/pdn.tcl) - its core ring already uses -connect_to_pads

# 83 pads -> 21 slots per side (pad pitch ~89 um), same core inset as mac_2/mac_3
export DIE_AREA  = 0.0 0.0 2500.0 2500.0
export CORE_AREA = 360.0 360.0 2140.0 2140.0

export USE_FILL = 1
export MAX_ROUTING_LAYER      = TopMetal2   # as in the ORFS IHP pad-ring reference (i2c-gpio-expander); Metal5 blocks the TopMetal PDN straps
export PLACE_DENSITY_LB_ADDON = 0.2
export TNS_END_PERCENT        = 100
export CTS_BUF_DISTANCE       = 60
