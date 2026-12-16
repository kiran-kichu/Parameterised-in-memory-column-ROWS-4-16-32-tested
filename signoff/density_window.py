# density_window.py - why is one 800x800 um window too empty? Split it into parts.
# usage: python3 density_window.py <file.gds> <x1> <y1> <x2> <y2>   (window in um)
import sys
import klayout.db as db

gds = sys.argv[1]
x1, y1, x2, y2 = [float(a) for a in sys.argv[2:6]]
ly = db.Layout()
ly.read(gds)
top = ly.top_cell()
um = 1 / ly.dbu                                   # 1 um in database units

win = db.Region(db.Box(int(x1*um), int(y1*um), int(x2*um), int(y2*um)))

# where is the SRAM macro? (find its instance inside chip_top, at any depth)
sram = db.Region()
it = top.begin_instances_rec()
while not it.at_end():
    if it.inst_cell().name.startswith("RM_IHPSG13"):
        box = it.inst_cell().bbox().transformed(it.trans() * it.inst_trans())
        sram.insert(box)
    it.next()
print("SRAM boxes (um):", [str(b.to_dtype(ly.dbu)) for b in sram.each()])

halo = (sram.sized(int(30*um)) - sram)            # 30 um ring around the SRAM
parts = {"whole window": win,
         "SRAM area":    sram & win,
         "30um around SRAM": halo & win,
         "rest of window":   win - sram.sized(int(30*um))}

for name, num in {"Metal2": 10, "Metal3": 30, "Metal4": 50}.items():
    box = win.bbox()
    metal = (db.Region(top.begin_shapes_rec_touching(ly.layer(num, 0), box)) +
             db.Region(top.begin_shapes_rec_touching(ly.layer(num, 22), box))).merged()
    print(f"\n{name}")
    for pname, part in parts.items():
        a = part.area()
        if a == 0:
            continue
        d = (metal & part).area() / a * 100
        print(f"  {pname:18} {a/um/um:10.0f} um2   density {d:5.1f} %")
