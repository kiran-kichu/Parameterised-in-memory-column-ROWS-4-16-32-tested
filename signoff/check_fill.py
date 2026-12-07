# check_fill.py - how much dummy fill was added, and the metal density of each layer
# usage: python3 check_fill.py <file.gds>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
die = top.dbbox().width() * top.dbbox().height()        # die area in um^2

# name: (drawing layer, fill layer) in IHP SG13G2 numbers
layers = {"Metal1": 8, "Metal2": 10, "Metal3": 30, "Metal4": 50,
          "Metal5": 67, "TopMetal1": 126, "TopMetal2": 134}

print(f"die area: {die/1e6:.2f} mm2")
print(f"{'layer':10} {'fill shapes':>12} {'density':>8}   (rule for Metal1-5: 35-60 %)")
for name, num in layers.items():
    drawn = db.Region(top.begin_shapes_rec(ly.layer(num, 0)))
    fill  = db.Region(top.begin_shapes_rec(ly.layer(num, 22)))
    total = (drawn + fill).merged()                     # metal = real wires + fill
    dens  = total.area() * ly.dbu**2 / die * 100        # area is in dbu^2 -> um^2
    print(f"{name:10} {fill.count():12d} {dens:7.1f} %")
