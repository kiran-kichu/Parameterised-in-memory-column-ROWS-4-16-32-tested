# pad_conn.py - metal-only: is the core's VDD net connected to the pads' vdd rail,
# and the core's VSS net to the pads' vss rail? (counts the pad-ring cells reached)
# usage: python3 pad_conn.py <file.gds>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
l2n = db.LayoutToNetlist(db.RecursiveShapeIterator(ly, top, []))
metals = [8, 10, 30, 50, 67, 126, 134]
vias   = [19, 29, 49, 66, 125, 133]
m = {}
for n in metals:
    drawn = l2n.make_layer(ly.layer(n, 0), f"m{n}")
    pin   = l2n.make_layer(ly.layer(n, 2), f"p{n}")
    text  = l2n.make_text_layer(ly.layer(n, 25), f"t{n}")
    l2n.connect(drawn); l2n.connect(pin); l2n.connect(drawn, pin)
    l2n.connect(drawn, text); l2n.connect(pin, text)
    m[n] = drawn
for v, a, b in zip(vias, metals, metals[1:]):
    via = l2n.make_layer(ly.layer(v, 0), f"v{v}")
    l2n.connect(via); l2n.connect(via, m[a]); l2n.connect(via, m[b])
l2n.extract_netlist()
tc = l2n.netlist().circuit_by_name(top.name)

core = {}                                   # "VDD"/"VSS" -> top net id, taken from standard cells
pads = {"VDD": set(), "VSS": set()}         # pad-ring cells whose vdd / vss rail is on that net
for sc in tc.each_subcircuit():
    cell = sc.circuit_ref()
    is_pad = cell.name.startswith(("sg13g2_IOPad", "sg13g2_Corner", "sg13g2_Filler"))
    is_std = cell.name.startswith("sg13g2_") and not is_pad
    for pin in cell.each_pin():
        inner, outer = cell.net_for_pin(pin.id()), sc.net_for_pin(pin.id())
        if not inner or not outer:
            continue
        labels = {x.upper() for x in inner.expanded_name().split(",")}
        for supply in ("VDD", "VSS"):
            if supply in labels and is_std:
                core[supply] = outer.cluster_id                   # the core's supply net
            if supply in labels and is_pad:
                pads[supply].add((sc.id(), outer.cluster_id))     # this pad's rail and its net

for supply in ("VDD", "VSS"):
    net = core.get(supply)
    reached = {sid for sid, nid in pads[supply] if nid == net}
    print(f"core {supply}: connected to the {supply.lower()} rail of {len(reached)} pad-ring cells")
