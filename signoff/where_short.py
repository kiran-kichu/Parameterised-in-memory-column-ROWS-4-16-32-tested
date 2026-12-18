# where_short.py - find WHERE our own TopMetal1 (ring, stripes, straps drawn in chip_top)
# lands on pad-ring TopMetal1 bands of different supplies (a short between two rails).
# usage: python3 where_short.py <file.gds>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
tm1, txt = ly.layer(126, 0), ly.layer(126, 25)
names = ("vdd", "vss", "iovdd", "iovss")

ours = db.Region(top.shapes(tm1)).merged()          # only chip_top's own TopMetal1 shapes
bands = {n: db.Region() for n in names}             # pad-ring TopMetal1 bands, sorted by their label
for inst in top.each_inst():
    c = inst.cell
    if not c.name.startswith(("sg13g2_IOPad", "sg13g2_Corner", "sg13g2_Filler")):
        continue
    polys = db.Region(c.begin_shapes_rec(tm1)).merged()
    texts = db.Texts(c.begin_shapes_rec(txt))
    for n in names:
        bands[n] += polys.interacting(texts.with_text(n, False)).transformed(inst.cplx_trans)

found = 0
for poly in ours.each():
    p = db.Region(poly)
    touched = {n: p & bands[n] for n in names if not (p & bands[n]).is_empty()}
    if len(touched) > 1:                             # one piece of our metal on two different rails
        found += 1
        print(f"our TopMetal1 piece {poly.bbox().to_dtype(ly.dbu)} touches pad rails: {sorted(touched)}")
        for n, r in touched.items():
            for box in list(r.each())[:3]:
                print(f"    on '{n}' band at {box.bbox().to_dtype(ly.dbu)}")
print("pieces of our TopMetal1 touching more than one pad rail:", found)
