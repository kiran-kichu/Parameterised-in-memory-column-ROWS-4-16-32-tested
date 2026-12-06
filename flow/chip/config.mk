export DESIGN_NAME     = chip_top
export DESIGN_NICKNAME = smacd_chip
export PLATFORM        = ihp-sg13g2

SRC = $(DESIGN_HOME)/src/$(DESIGN_NICKNAME)
export VERILOG_FILES = $(SRC)/picosoc.v $(SRC)/picorv32.v $(SRC)/spimemio.v \
                       $(SRC)/simpleuart.v $(SRC)/sram_wrap.v $(SRC)/cim_mvm.v \
                       $(SRC)/cim_mmio.v $(SRC)/chip_core.v $(SRC)/chip_top.v \
                       $(PLATFORM_DIR)/verilog/sg13g2_io.v
export VERILOG_DEFINES = -DPICOSOC_MEM=sram_wrap
export SDC_FILE = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

SRAM = RM_IHPSG13_1P_512x64_c2_bm_bist
SRAM_LIB = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/lib
export ADDITIONAL_LEFS += $(PLATFORM_DIR)/lef/$(SRAM).lef \
                          $(PLATFORM_DIR)/lef/sg13g2_io.lef \
                          $(PLATFORM_DIR)/lef/bondpad_70x70.lef
export ADDITIONAL_LIBS += $(SRAM_LIB)/$(SRAM)_typ_1p20V_25C.lib \
                          $(PLATFORM_DIR)/lib/sg13g2_io_typ_1p2V_3p3V_25C.lib
export ADDITIONAL_SLOW_LIBS += $(SRAM_LIB)/$(SRAM)_slow_1p08V_125C.lib \
                               $(PLATFORM_DIR)/lib/sg13g2_io_slow_1p08V_3p0V_125C.lib
export ADDITIONAL_FAST_LIBS += $(SRAM_LIB)/$(SRAM)_fast_1p32V_m55C.lib \
                               $(PLATFORM_DIR)/lib/sg13g2_io_fast_1p32V_3p6V_m40C.lib
export ADDITIONAL_GDS += $(PLATFORM_DIR)/gds/$(SRAM).gds \
                         $(PLATFORM_DIR)/gds/sg13g2_io.gds

export DIE_AREA  = 0.0 0.0 1801.92 1803.06
export CORE_AREA = 351.36 351.54 1451.52 1451.52

export IO_NORTH_PINS = sg13g2_IOPad_flash_csb sg13g2_IOPad_flash_clk sg13g2_IOPad_flash_io0 \
                       sg13g2_IOPad_flash_io1 sg13g2_IOPad_flash_io2 sg13g2_IOPad_flash_io3
export IO_EAST_PINS  = sg13g2_IOPad_vdd sg13g2_IOPad_vss
export IO_SOUTH_PINS = sg13g2_IOPad_clk sg13g2_IOPad_rst_n sg13g2_IOPad_uart_rx sg13g2_IOPad_uart_tx
export IO_WEST_PINS  = sg13g2_IOPad_iovdd sg13g2_IOPad_iovss
export FOOTPRINT_TCL = $(PLATFORM_DIR)/pad.tcl

export GLOBAL_CONNECT_TCL = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/global_connect.tcl
export PDN_TCL            = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/pdn.tcl
export MACRO_PLACE_HALO   = 20 20
export PLACE_DENSITY      = 0.60
export MAX_ROUTING_LAYER  = TopMetal2
export TNS_END_PERCENT    = 100
export CORNERS            = slow fast

# ihp-sg13g2 reads typical-corner macro libs from ADDITIONAL_TYP_LIBS (into LIB_FILES for yosys)
export ADDITIONAL_TYP_LIBS += $(SRAM_LIB)/$(SRAM)_typ_1p20V_25C.lib

# never let synthesis/repair use pad cells or the SRAM as logic (they look like buffers)
export DONT_USE_CELLS += sg13g2_IOPad* RM_IHPSG13*

# fix hold with 0.1 ns extra margin (SRAM data-input hold at the fast corner)
export HOLD_SLACK_MARGIN = 0.1
