#!/bin/bash
# make_lvs_deck.sh - copy IHP's KLayout LVS deck to tech/lvs_smacd and make the IHP hard IP
# (I/O pad cells, SRAM macro) black boxes: LVS then checks every connection to their pins,
# but not their transistors (verified by IHP). The original deck is not changed.
set -e
T=$HOME/IHP-Open-PDK/ihp-sg13g2/libs.tech/klayout/tech
rm -rf $T/lvs_smacd
cp -r $T/lvs $T/lvs_smacd
sed -i "/^  align$/i\\  # SMACD: IHP hard IP (I/O pad cells, SRAM macro) are black boxes: only their pins are compared\\n  ['sg13g2_IOPad*', 'RM_IHPSG13_1P_512x64_c2_bm_bist', 'SG13G2_IOPAD*', 'RM_IHPSG13_1P_512X64_C2_BM_BIST'].each { |c| blank_circuit(c) }" $T/lvs_smacd/sg13g2.lvs
grep -n "blank_circuit" $T/lvs_smacd/sg13g2.lvs
