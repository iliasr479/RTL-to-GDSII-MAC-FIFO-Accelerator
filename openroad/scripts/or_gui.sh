#!/usr/bin/env bash
# or_gui.sh <stage> [variant]  - open the OpenROAD GUI (interactive window via WSLg)
#   stage: 2_floorplan | 3_place | 4_cts | 5_route | 6_final
# Example: bash or_gui.sh 2_floorplan chip_die2320
ST=${1:-6_final}; V=${2:-chip_die2320}; D=mac_pads16
FLOW=$HOME/OpenROAD-flow-scripts/flow
R=results/ihp-sg13g2/$D/$V
[ -f "$FLOW/$R/$ST.odb" ] || { echo "not found: $FLOW/$R/$ST.odb"; exit 1; }
echo "read_db $R/$ST.odb" > "$FLOW/.open_gui.tcl"
docker run --rm -it -u "$(id -u):$(id -g)" \
  -e DISPLAY="${DISPLAY:-:0}" -e WAYLAND_DISPLAY="$WAYLAND_DISPLAY" -e XDG_RUNTIME_DIR=/tmp \
  -e QT_X11_NO_MITSHM=1 -e LIBGL_ALWAYS_SOFTWARE=1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix -v /mnt/wslg:/mnt/wslg \
  -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow openroad/orfs:latest \
  bash -c "source ../env.sh >/dev/null 2>&1; openroad -gui -no_splash .open_gui.tcl"
