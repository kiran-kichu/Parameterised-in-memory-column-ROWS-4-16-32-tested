#!/bin/bash
# run_lvs_chip.sh - full-chip LVS for chip_top (pads + SRAM + logic), IHP SG13G2, KLayout
set -e
ORFS=$HOME/OpenROAD-flow-scripts/flow
RES=$ORFS/results/ihp-sg13g2/smacd_chip/base
P=$ORFS/platforms/ihp-sg13g2/cdl
LVS=$HOME/IHP-Open-PDK/ihp-sg13g2/libs.tech/klayout/tech/lvs_smacd
HERE=$(cd "$(dirname "$0")" && pwd)

# 1. export the chip netlist, then add the definitions of every cell type it uses
cd $ORFS
openroad -exit $HERE/write_cdl_chip.tcl
# pad-ring corners/fillers contain no devices (only rail metal): leave them out of the
# reference netlist, so LVS flattens their metal into chip_top (KLayout "align")
sed -i -E "/ sg13g2_(Corner|Filler[0-9]+)$/d" $RES/6_final.cdl
# IOVSS and VSS share the p-substrate: the extraction merges them, so join them here too
sed -i -E "s/ IOVSS( |$)/ VSS\1/g" $RES/6_final.cdl
# these 3 pad types have their iovdd rail in 2 pieces that only join outside the cell:
# give them a 2nd iovdd pin (iovdd_x) and connect it to IOVDD, as in the layout
sed -i -E "s/ (sg13g2_IOPad(Vdd|Out4mA|InOut4mA))$/ IOVDD \1/" $RES/6_final.cdl
cat $P/sg13g2_stdcell.cdl $HOME/IHP-Open-PDK/ihp-sg13g2/libs.ref/sg13g2_io/cdl/sg13g2_io.cdl $P/RM_IHPSG13_1P_512x64_c2_bm_bist.cdl $HERE/bondpad_70x70.cdl \
    $RES/6_final.cdl > $RES/6_final_chip_lvs.cdl
sed -i -E "s/^(\.SUBCKT sg13g2_IOPad(Vdd|Out4mA|InOut4mA) .*)$/\1 iovdd_x/" $RES/6_final_chip_lvs.cdl

# 2. run IHP's KLayout LVS on the final (filled) GDS
rm -rf $HERE/lvs_chip
cd $LVS
python3 run_lvs.py --layout=$RES/6_final_filled.gds --netlist=$RES/6_final_chip_lvs.cdl \
  --topcell=chip_top --run_mode=deep --disable_tap_extraction --implicit_nets=iovdd,iovss --run_dir=$HERE/lvs_chip \
  || echo "### run_lvs.py reported a problem - see the report below"

# 3. print any mismatches
python3 $HERE/lvs_report.py $(ls $HERE/lvs_chip/*.lvsdb | head -1)
