#!/bin/bash
# run_lvs.sh - LVS for cim_mvm (IHP SG13G2, KLayout). Run after the ORFS flow.
set -e
ORFS=$HOME/OpenROAD-flow-scripts/flow
RES=$ORFS/results/ihp-sg13g2/cim_mvm/base
LVS=$HOME/IHP-Open-PDK/ihp-sg13g2/libs.tech/klayout/tech/lvs
HERE=$(cd "$(dirname "$0")" && pwd)

# 1. export netlist (incl. fill/decap cells) and add the std-cell definitions
cd $ORFS
openroad -exit $HERE/write_cdl.tcl
cat platforms/ihp-sg13g2/cdl/sg13g2_stdcell.cdl $RES/6_final.cdl > $RES/6_final_lvs.cdl

# 2. run IHP's KLayout LVS
cd $LVS
python3 run_lvs.py --layout=$RES/6_final.gds --netlist=$RES/6_final_lvs.cdl \
  --topcell=cim_mvm --run_mode=deep --disable_tap_extraction --run_dir=$HERE/lvs_run

# 3. print any mismatches
python3 $HERE/lvs_report.py $HERE/lvs_run/6_final.lvsdb
