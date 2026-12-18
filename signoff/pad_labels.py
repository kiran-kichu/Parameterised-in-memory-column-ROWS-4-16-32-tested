# pad_labels.py - where are the power-rail labels inside one pad cell's GDS?
# usage: python3 pad_labels.py <sg13g2_io.gds> <cell name>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
cell = ly.cell(sys.argv[2])
for li in ly.layer_indexes():
    info = ly.get_info(li)
    it = cell.begin_shapes_rec(li)
    while not it.at_end():
        s = it.shape()
        if s.is_text():
            t = s.text.transformed(it.trans())
            name = t.string.lower()
            if name in ("vdd", "vss", "iovdd", "iovss"):
                print(f"{t.string:6} layer {info.layer}/{info.datatype}   y = {t.y * ly.dbu:8.2f} um")
        it.next()
