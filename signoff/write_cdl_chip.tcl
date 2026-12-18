# write_cdl_chip.tcl - export the finished chip_top as a CDL netlist for LVS
read_db results/ihp-sg13g2/smacd_chip/base/6_final.odb
set P platforms/ihp-sg13g2/cdl
write_cdl -include_fillers \
  -masters "$P/sg13g2_stdcell.cdl $::env(HOME)/IHP-Open-PDK/ihp-sg13g2/libs.ref/sg13g2_io/cdl/sg13g2_io.cdl $P/RM_IHPSG13_1P_512x64_c2_bm_bist.cdl $::env(HOME)/smacd-imc/signoff/bondpad_70x70.cdl" \
  results/ihp-sg13g2/smacd_chip/base/6_final.cdl
