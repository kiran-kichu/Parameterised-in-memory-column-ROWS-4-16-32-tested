# density_windows.py - check the IHP MFil.h rule ourselves: every 800x800 um window
# (stepped by 400 um) must have >= 25 % Metal2/3/4 (real wires + fill)
# usage: python3 density_windows.py <file.gds>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
um = 1 / ly.dbu
die = top.bbox()
SIZE, STEP, LIMIT = 800, 400, 25.0

# window start points: 0, 400, 800, ... plus one window touching the far die edge
def starts(length):
    pts = [p for p in range(0, int(length - SIZE) + 1, STEP)]
    if pts[-1] < length - SIZE:
        pts.append(length - SIZE)
    return pts
starts_x = starts(die.width() / um)
starts_y = starts(die.height() / um)

worst_all = 100.0
for name, num in {"Metal2": 10, "Metal3": 30, "Metal4": 50}.items():
    metal = (db.Region(top.begin_shapes_rec(ly.layer(num, 0))) +
             db.Region(top.begin_shapes_rec(ly.layer(num, 22)))).merged()
    print(f"\n{name}   (only failing windows are listed)")
    worst = 100.0
    for y in starts_y:
        for x in starts_x:
            win = db.Region(db.Box(int(x*um), int(y*um), int((x+SIZE)*um), int((y+SIZE)*um)))
            d = (metal & win).area() / win.area() * 100
            worst = min(worst, d)
            if d < LIMIT:                         # only print the windows that fail
                print(f"  window x {x:6.0f}-{x+SIZE:6.0f}  y {y:6.0f}-{y+SIZE:6.0f}   {d:5.1f} %  FAIL")
    print(f"  worst window: {worst:.1f} %")
    worst_all = min(worst_all, worst)
print("\nRESULT:", "PASS" if worst_all >= LIMIT else "FAIL", f"(worst {worst_all:.1f} %)")
