add_global_connection -net {VDD} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -pin_pattern {^VSS$} -ground
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD!$} -power
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDDARRAY!$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS!$} -ground
global_connect

set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

define_pdn_grid -name {grid} -voltage_domains {CORE} -pins {TopMetal1 TopMetal2}
add_pdn_stripe -grid {grid} -layer {Metal1} -width {0.44} -pitch {7.56} -offset {0} \
  -followpins -extend_to_core_ring
add_pdn_ring -grid {grid} -layers {Metal5 TopMetal1} -widths {8.0} -spacings {5.0} \
  -core_offsets {4.5} -connect_to_pads
add_pdn_stripe -grid {grid} -layer {TopMetal1} -width {4.0} -pitch {60.0} -offset {10.0} \
  -extend_to_core_ring
add_pdn_stripe -grid {grid} -layer {TopMetal2} -width {4.0} -pitch {60.0} -offset {10.0} \
  -extend_to_core_ring
add_pdn_connect -grid {grid} -layers {Metal1 TopMetal1}
add_pdn_connect -grid {grid} -layers {Metal5 TopMetal1}
add_pdn_connect -grid {grid} -layers {Metal5 TopMetal2}
add_pdn_connect -grid {grid} -layers {TopMetal1 TopMetal2}

define_pdn_grid -name {sram_grid} -voltage_domains {CORE} \
  -macro -cells {RM_IHPSG13_1P_512x64_c2_bm_bist} -grid_over_boundary
add_pdn_connect -grid {sram_grid} -layers {Metal4 TopMetal1}
