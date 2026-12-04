# write_cdl.tcl - export the finished cim_mvm as a CDL netlist for LVS
read_db results/ihp-sg13g2/cim_mvm/base/6_final.odb
write_cdl -include_fillers -masters platforms/ihp-sg13g2/cdl/sg13g2_stdcell.cdl results/ihp-sg13g2/cim_mvm/base/6_final.cdl
