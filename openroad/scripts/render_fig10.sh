#!/usr/bin/env bash
# render_fig10.sh [variant] - Fig. 10 in the old paper style:
#  fig10a_floorplan_style.png : OpenROAD floorplan, pad ring only
#  fig10b_gds_ihp_colors.png  : KLayout GDS render with the IHP SG13G2 layer colours
V=${1:-chip_die2320}; D=mac_pads16
WIN=${MAC_WORK:-$HOME/mac_openroad}; FLOW=$HOME/OpenROAD-flow-scripts/flow; IMAGE=openroad/orfs:latest
cp "$WIN/fig10_floorplan.tcl" "$WIN/render_gds.py" "$FLOW/"
R=results/ihp-sg13g2/$D/$V; O=$WIN/density/$V/images; mkdir -p "$O"
docker run --rm -u "$(id -u):$(id -g)" -e QT_QPA_PLATFORM=offscreen \
  -e ODB=/OpenROAD-flow-scripts/flow/$R/2_floorplan.odb -e PNG=/OpenROAD-flow-scripts/flow/$R/fig10a.png \
  -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE \
  bash -c "source ../env.sh >/dev/null 2>&1; timeout 180 openroad -gui -no_splash fig10_floorplan.tcl" > "$O/log_fig10a.txt" 2>&1
cp "$FLOW/$R/fig10a.png" "$O/fig10a_floorplan_style.png" && echo "OK fig10a"
docker run --rm -u "$(id -u):$(id -g)" -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE bash -c '
  source ../env.sh >/dev/null 2>&1
  LYP=$(find /OpenROAD-flow-scripts /usr /opt -name "*.lyp" 2>/dev/null | grep -i -E "sg13g2|ihp" | head -1)
  echo "LYP=$LYP"
  timeout 900 python3 render_gds.py '"$R"'/6_final.gds '"$R"'/fig10b.png "$LYP"' > "$O/log_fig10b.txt" 2>&1
cp "$FLOW/$R/fig10b.png" "$O/fig10b_gds_ihp_colors.png" && echo "OK fig10b"
grep -h "LYP=\|skip\|ERROR" "$O/log_fig10a.txt" "$O/log_fig10b.txt"
echo FIG10_DONE
