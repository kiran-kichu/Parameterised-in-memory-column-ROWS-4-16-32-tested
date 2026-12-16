# region_density.py - inside one rectangle: how much is real wire, how much is fill?
# usage: python3 region_density.py <file.gds> <x1> <y1> <x2> <y2>   (um)
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
um = 1 / ly.dbu
x1, y1, x2, y2 = [float(a) for a in sys.argv[2:6]]
box = db.Box(int(x1*um), int(y1*um), int(x2*um), int(y2*um))
area = box.area()

def cover(layer, datatype):
    r = db.Region(top.begin_shapes_rec_touching(ly.layer(layer, datatype), box)).merged()
    return (r & db.Region(box)).area() / area * 100

print(f"region {x1:.0f},{y1:.0f} - {x2:.0f},{y2:.0f} um")
print(f"  TRANS layer (26/0) covers {cover(26, 0):5.1f} %   (the filler keeps away from it)")
for name, num in {"Metal2": 10, "Metal3": 30, "Metal4": 50}.items():
    print(f"  {name}: wires {cover(num, 0):5.1f} %   fill {cover(num, 22):5.1f} %")
