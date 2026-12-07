# make_sealring.py - IHP SG13G2 seal ring around the whole die, using IHP's own PCell
# usage: python3 make_sealring.py <PDK_ROOT> <die_w_um> <die_h_um> <out.gds>
import sys, os
pdk, die_w, die_h, out = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), sys.argv[4]
kpy = os.path.join(pdk, "ihp-sg13g2/libs.tech/klayout/python")
sys.path[:0] = [kpy, os.path.join(kpy, "pycell4klayout-api/source/python")]
import pya
import sg13g2_pycell_lib              # registers the library "SG13_dev"

EDGE = 25.0                           # PCell default edgeBox (um), added on every side
ly = pya.Layout(); ly.dbu = 0.001
top = ly.create_cell("sealring")
lib = next(pya.Library.library_by_id(i) for i in pya.Library.library_ids()
           if pya.Library.library_by_id(i).name() == "SG13_dev")
pcell = lib.layout().pcell_declaration("sealring")
params = {"l": f"{die_w - 2*EDGE:.3f}u", "w": f"{die_h - 2*EDGE:.3f}u"}
seal = ly.add_pcell_variant(lib, pcell.id(), params)
top.insert(pya.CellInstArray(seal, pya.Trans()))
ly.flatten(top.cell_index(), -1, True)   # one flat cell, no library links
bb = top.dbbox()
print(f"sealring bbox: {bb.left:.3f} {bb.bottom:.3f} {bb.right:.3f} {bb.top:.3f} um")
ly.write(out)
