#!/usr/bin/env bash
# render_steps.sh [variant] - render placement / CTS / route views of a finished
# mac_pads16 run (default chip_die2320) for the presentation step slides.
V=${1:-chip_die2320}; D=mac_pads16
WIN=${MAC_WORK:-$HOME/mac_openroad}; FLOW=$HOME/OpenROAD-flow-scripts/flow; IMAGE=openroad/orfs:latest
cp "$WIN/save_image.tcl" "$FLOW/"
R=results/ihp-sg13g2/$D/$V; O=$WIN/density/$V/images; mkdir -p "$O"
for st in 2_floorplan 3_place 4_cts 5_route 6_final; do
  [ -f "$FLOW/$R/$st.odb" ] || { echo "missing $R/$st.odb"; continue; }
  docker run --rm -u "$(id -u):$(id -g)" -e QT_QPA_PLATFORM=offscreen \
    -e ODB=/OpenROAD-flow-scripts/flow/$R/$st.odb -e PNG=/OpenROAD-flow-scripts/flow/$R/img_$st.png \
    -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE \
    bash -c "source ../env.sh >/dev/null 2>&1; timeout 180 openroad -gui -no_splash save_image.tcl" > /dev/null 2>&1
  cp "$FLOW/$R/img_$st.png" "$O/" && echo "OK $st"
done
echo RENDER_DONE
