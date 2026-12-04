# lvs_report.py - print what does NOT match in a KLayout LVS result
import sys
import klayout.db as kdb

lvs = kdb.LayoutVsSchematic()
lvs.read(sys.argv[1])
xref = lvs.xref()
X = kdb.NetlistCrossReference
OK = (X.Match, X.MatchWithWarning, X.Skipped)

def name(obj):
    if obj is None:
        return "(missing)"
    if hasattr(obj, "expanded_name"):
        return obj.expanded_name()
    return obj.name

found = False
for cp in xref.each_circuit_pair():
    if cp.status() in OK:
        continue
    found = True
    print("CIRCUIT  layout:", name(cp.first()), "  schematic:", name(cp.second()),
          "  status:", cp.status())
    for kind, items in (("PIN",    xref.each_pin_pair(cp)),
                        ("NET",    xref.each_net_pair(cp)),
                        ("DEVICE", xref.each_device_pair(cp)),
                        ("SUBCKT", xref.each_subcircuit_pair(cp))):
        bad = [p for p in items if p.status() not in OK]
        print(f"  {kind}: {len(bad)} mismatched")
        for p in bad[:8]:
            print("     layout:", name(p.first()), "  <->  schematic:", name(p.second()))

if not found:
    print("No mismatched circuits found in the cross-reference.")
