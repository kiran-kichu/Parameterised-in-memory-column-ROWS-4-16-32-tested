# find_short.py - metal-only check: are VDD and VSS connected by METAL (wires + vias)?
# Builds nets from the 7 metal layers and their vias only (no transistors, no substrate),
# then reports every top-level net that reaches both a vdd-type and a vss-type label.
# usage: python3 find_short.py <file.gds>
import sys
import klayout.db as db

ly = db.Layout()
ly.read(sys.argv[1])
top = ly.top_cell()
l2n = db.LayoutToNetlist(db.RecursiveShapeIterator(ly, top, []))   # hierarchical mode

metals = [8, 10, 30, 50, 67, 126, 134]          # Metal1..Metal5, TopMetal1, TopMetal2
vias   = [19, 29, 49, 66, 125, 133]             # Via1..Via4, TopVia1, TopVia2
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

def kind(name):
    n = name.lower().replace("!", "")
    if n in ("vdd", "iovdd", "vddarray"): return "VDD:" + n
    if n in ("vss", "iovss"):             return "VSS:" + n
    return None

memo = {}
def labels(circuit, net):                        # all supply labels reachable from this net, downwards
    key = (circuit.cell_index, net.cluster_id)
    if key in memo: return memo[key]
    memo[key] = set()
    found = {k for k in (kind(x) for x in net.expanded_name().split(",")) if k}
    for ref in net.each_subcircuit_pin():
        sc = ref.subcircuit()
        inner = sc.circuit_ref().net_for_pin(ref.pin_id())
        if inner:
            found |= labels(sc.circuit_ref(), inner)
    memo[key] = found
    return found

tc = l2n.netlist().circuit_by_name(top.name)
bad = 0
for net in tc.each_net():
    found = labels(tc, net)
    if any(k.startswith("VDD") for k in found) and any(k.startswith("VSS") for k in found):
        bad += 1
        print("METAL SHORT? net", net.expanded_name(), "reaches", sorted(found))
print("nets with both supply and ground labels:", bad)
