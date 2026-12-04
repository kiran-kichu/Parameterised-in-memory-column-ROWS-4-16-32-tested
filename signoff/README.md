# cim_mvm signoff status (IHP SG13G2, ORFS)

- Timing: met at 100 MHz (10 ns), worst slack +1.39 ns
- Detailed route DRC: 0 violations, antenna: 0
- KLayout DRC (sg13g2_minimal): all shape rules 0
- LVS (IHP KLayout deck): PASS, netlists match (run: signoff/run_lvs.sh)
- Density (M2/M3/M4 = 21.0 / 22.1 / 32.7 %, min 35 %): fill too sparse on the
  dense routing layers at block level -> resolved at top level with IHP's fill script
