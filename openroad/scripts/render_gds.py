# render_gds.py <in.gds> <out.png> [layers.lyp]  - KLayout headless GDS render
import sys, klayout.lay as lay
v = lay.LayoutView()
v.load_layout(sys.argv[1], True)
if len(sys.argv) > 3 and sys.argv[3]:
    v.load_layer_props(sys.argv[3])
v.max_hier(); v.zoom_fit()
v.save_image(sys.argv[2], 2400, 2400)
print("wrote", sys.argv[2])
