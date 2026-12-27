#!/usr/bin/env bash
# =====================================================================
# final_runs.sh - full RTL->GDS OpenROAD runs at the Cadence optimum
# (100 MHz, in 2.0 ns, out 0.1 ns), slow corner, Yosys ABC area:
#   A) mac_pads16 : 16-bit Cadence RTL + IHP pad ring   (paper Fig. 10, Table III)
#   B) mac_core   : 8 / 16 / 32-bit core only           (cross-width table)
# Then renders floorplan / final layout / GDS images and copies all
# reports + logs + images (+ pad-ring GDS) to $MAC_WORK/final_runs
# =====================================================================
WIN=${MAC_WORK:-$HOME/mac_openroad}
FLOW=$HOME/OpenROAD-flow-scripts/flow
IMAGE=openroad/orfs:latest
mkdir -p "$HOME/mac_or" "$FLOW/sweep_out" "$WIN/final_runs"
cp "$WIN/orfs_run.sh" "$WIN/save_image.tcl" "$WIN/render_gds.py" "$HOME/mac_or/"; chmod +x "$HOME/mac_or/orfs_run.sh"
for d in mac_core mac_pads16; do
  mkdir -p "$FLOW/designs/src/$d" "$FLOW/designs/ihp-sg13g2/$d"
  cp "$WIN/or_design/src/$d/"*                "$FLOW/designs/src/$d/"
  cp "$WIN/or_design/ihp-sg13g2/$d/"*.{mk,sdc} "$FLOW/designs/ihp-sg13g2/$d/" 2>/dev/null
  cp "$WIN/or_design/ihp-sg13g2/$d/"*.tcl      "$FLOW/designs/ihp-sg13g2/$d/" 2>/dev/null
done
cp "$HOME/mac_or/save_image.tcl" "$HOME/mac_or/render_gds.py" "$FLOW/"

run() {  # run <design> <variant> [extra make vars...]
  local d=$1 v=$2; shift 2; local s=$(date +%s)
  "$HOME/mac_or/orfs_run.sh" DESIGN_CONFIG=./designs/ihp-sg13g2/$d/config.mk FLOW_VARIANT=$v ABC_AREA=1 "$@" \
      > "$FLOW/sweep_out/final_${d}_${v}.out" 2>&1
  local rc=$?; echo "$(date +%H:%M:%S) $d/$v finished rc=$rc in $(( ($(date +%s)-s)/60 )) min" | tee -a "$WIN/final_runs/progress.txt"
  echo "rc=$rc runtime_s=$(( $(date +%s)-s ))" > "$FLOW/sweep_out/final_${d}_${v}.status"
}
# which runs:  bash final_runs.sh            -> all four
#              bash final_runs.sh pads       -> only the pad-ring run
#              IMG_ONLY="w16 w8 w32" bash final_runs.sh pads -> + images of finished core runs
SEL=${*:-"pads w16 w8 w32"}
clean() { rm -rf "$FLOW"/{results,logs,reports,objects}/ihp-sg13g2/$1/$2; }   # fresh run -> true runtime
echo "===== $(date +%H:%M:%S) final runs start: $SEL" | tee -a "$WIN/final_runs/progress.txt"
LIST=""
for s in $SEL; do case $s in
  pads) clean mac_pads16 final_cad; run mac_pads16 final_cad & LIST+=" mac_pads16/final_cad" ;;
  w16)  clean mac_core final_w16;  run mac_core final_w16 MAC_W=16 & LIST+=" mac_core/final_w16" ;;
  w8)   clean mac_core final_w8;   run mac_core final_w8  MAC_W=8  & LIST+=" mac_core/final_w8" ;;
  w32)  clean mac_core final_w32;  run mac_core final_w32 MAC_W=32 & LIST+=" mac_core/final_w32" ;;
esac; done
wait
# images only (flow already finished earlier): IMG_ONLY="w16 w8 w32"
for s in $IMG_ONLY; do case $s in
  pads) LIST+=" mac_pads16/final_cad" ;;
  w16|w8|w32) LIST+=" mac_core/final_$s" ;;
esac; done

# ---------- images + copy ----------
LYP=$(cd "$FLOW" && ls platforms/ihp-sg13g2/*.lyp 2>/dev/null | head -1)
for dv in $LIST; do
  d=${dv%/*}; v=${dv#*/}; R=results/ihp-sg13g2/$d/$v; O="$WIN/final_runs/${d}_${v}"
  rm -rf "$O"; mkdir -p "$O/images"
  cp -r "$FLOW/reports/ihp-sg13g2/$d/$v" "$O/reports" 2>/dev/null
  cp -r "$FLOW/logs/ihp-sg13g2/$d/$v"    "$O/logs"    2>/dev/null
  cp "$FLOW/sweep_out/final_${d}_${v}".{out,status} "$O/" 2>/dev/null
  for st in 2_floorplan 3_place 4_cts 5_route 6_final; do
    [ -f "$FLOW/$R/$st.odb" ] || continue
    docker run --rm -u "$(id -u):$(id -g)" -e QT_QPA_PLATFORM=offscreen \
      -e ODB=/OpenROAD-flow-scripts/flow/$R/$st.odb -e PNG=/OpenROAD-flow-scripts/flow/$R/img_$st.png \
      -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE \
      bash -c "source ../env.sh >/dev/null 2>&1; timeout 180 openroad -gui -no_splash save_image.tcl" \
      > "$O/images/log_$st.txt" 2>&1
    cp "$FLOW/$R/img_$st.png" "$O/images/" 2>/dev/null
  done
  if [ -f "$FLOW/$R/6_final.gds" ]; then
    docker run --rm -u "$(id -u):$(id -g)" -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE \
      bash -c "source ../env.sh >/dev/null 2>&1; timeout 900 python3 render_gds.py $R/6_final.gds $R/img_gds.png $LYP" \
      > "$O/images/log_gds.txt" 2>&1
    cp "$FLOW/$R/img_gds.png" "$O/images/" 2>/dev/null
    [ "$d" = mac_pads16 ] && cp "$FLOW/$R/6_final.gds" "$O/"
  fi
done
echo "===== $(date +%H:%M:%S) FINAL_DONE" | tee -a "$WIN/final_runs/progress.txt"
