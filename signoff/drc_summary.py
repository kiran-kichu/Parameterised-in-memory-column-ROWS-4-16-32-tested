# drc_summary.py - list every violated rule in a KLayout DRC report, with where it is
# usage: python3 drc_summary.py <report.lyrdb>
import sys
import klayout.rdb as rdb

db = rdb.ReportDatabase("")
db.load(sys.argv[1])
for cat in db.each_category():
    if cat.num_items() == 0:
        continue                                   # rule passed: nothing to show
    print(f"\n{cat.name()}: {cat.num_items()} marker(s)")
    print(f"  {cat.description[:110]}")
    for item in db.each_item_per_category(cat.rdb_id()):
        for v in item.each_value():
            print("   ", str(v)[:110])            # shape (where) or text (measured value)
