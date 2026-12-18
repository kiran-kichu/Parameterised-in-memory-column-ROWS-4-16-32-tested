# pad_pins.py - in the extracted layout netlist: which top-level net does each pin of the
# given pad types connect to? (to find out what the unnamed pin "$2" really is)
# usage: python3 pad_pins.py <file.lvsdb>
import sys
import klayout.db as db

lvs = db.LayoutVsSchematic()
lvs.read(sys.argv[1])
top = lvs.netlist().circuit_by_name("chip_top")
want = ("sg13g2_IOPadVdd", "sg13g2_IOPadOut4mA", "sg13g2_IOPadInOut4mA", "sg13g2_IOPadIn")

for sc in top.each_subcircuit():
    cell = sc.circuit_ref()
    if cell.name not in want:
        continue
    print(f"\n{sc.expanded_name()}  ({cell.name})")
    for pin in cell.each_pin():
        net = sc.net_for_pin(pin.id())
        name = net.expanded_name() if net else "(not connected)"
        print(f"   pin {pin.expanded_name():12} -> top net {name}")
