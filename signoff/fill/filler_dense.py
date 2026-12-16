# filler_dense.py - IHP fill, with our denser small-square Metal2-4 fill
# usage: klayout -n sg13g2 -zz -r filler_dense.py -rd output_file=<out.gds> -rd metal_macro=<dense.lym> <in.gds>
import os, sys, pya
try:
    output_file, metal_macro
except NameError:
    print("need -rd output_file=... and -rd metal_macro=...")
    sys.exit(1)
pdk_macros = os.path.join(os.environ["PDK_ROOT"], os.environ["PDK"], "libs.tech/klayout/tech/macros")
steps = [("ActGatP (IHP original)", os.path.join(pdk_macros, "sg13g2_filler_ActGatP.lym")),
         ("Metal (our dense copy)", metal_macro),
         ("TopMetal (IHP original)", os.path.join(pdk_macros, "sg13g2_filler_TopMetal.lym"))]
for name, path in steps:
    print("Start filling", name)
    pya.Macro(path).run()                 # each macro fills the open layout in place
pya.CellView.active().layout().write(output_file)
