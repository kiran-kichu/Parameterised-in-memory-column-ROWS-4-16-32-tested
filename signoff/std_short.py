# std_short.py - metal-only, using ONLY standard-cell pins (their VDD/VSS labels are reliable):
# do the standard cells' VDD pins and VSS pins end up on the same top-level metal net?
# usage: python3 std_short.py <file.gds>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
# optional 3rd argument: cell-name prefixes (comma separated) whose TopMetal1 + TopVia1 shapes are
# removed before the check - to test whether the short needs the metal inside those cells
if len(sys.argv) > 3:
    prefixes = tuple(sys.argv[3].split(","))
    for c in ly.each_cell():
        if c.name.startswith(prefixes):
            for n, d in ((126, 0), (126, 2), (125, 0)):
                li = ly.find_layer(db.LayerInfo(n, d))
                if li is not None:
                    c.shapes(li).clear()
l2n = db.LayoutToNetlist(db.RecursiveShapeIterator(ly, top, []))   # hierarchical mode
k = int(sys.argv[2]) if len(sys.argv) > 2 else 7        # use only the lowest k metal layers
metals = [8, 10, 30, 50, 67, 126, 134][:k]
vias   = [19, 29, 49, 66, 125, 133][:k-1]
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
if tc is None:                                    # nothing connects at the top on these layers
    print("shorted nets: 0 (no top-level connections on these layers)")
    sys.exit(0)
vdd_nets, vss_nets, names = {}, {}, {}
for sc in tc.each_subcircuit():
    cell = sc.circuit_ref()
    if not cell.name.startswith("sg13g2_") or cell.name.startswith(("sg13g2_IOPad", "sg13g2_Corner", "sg13g2_Filler")):
        continue                                  # standard cells only
    for pin in cell.each_pin():
        inner = cell.net_for_pin(pin.id())
        outer = sc.net_for_pin(pin.id())
        if not inner or not outer:
            continue
        label = inner.expanded_name().upper()
        names[outer.cluster_id] = outer.expanded_name()
        if label == "VDD": vdd_nets[outer.cluster_id] = vdd_nets.get(outer.cluster_id, 0) + 1
        if label == "VSS": vss_nets[outer.cluster_id] = vss_nets.get(outer.cluster_id, 0) + 1

print("top nets carrying std-cell VDD pins:", len(vdd_nets), [names[k] for k in list(vdd_nets)[:5]])
print("top nets carrying std-cell VSS pins:", len(vss_nets), [names[k] for k in list(vss_nets)[:5]])
both = set(vdd_nets) & set(vss_nets)
for k in both:
    print(f"REAL METAL SHORT: top net {names[k]} has {vdd_nets[k]} std-cell VDD pins and {vss_nets[k]} std-cell VSS pins")
print("shorted nets:", len(both))
