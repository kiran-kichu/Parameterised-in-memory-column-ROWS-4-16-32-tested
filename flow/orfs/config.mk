export DESIGN_NAME     = cim_mvm
export DESIGN_NICKNAME = cim_mvm
export PLATFORM        = ihp-sg13g2

export VERILOG_FILES = $(DESIGN_HOME)/src/$(DESIGN_NICKNAME)/cim_mvm.v
export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

export CORE_UTILIZATION = 40
export PLACE_DENSITY    = 0.65
export USE_FILL         = 1
