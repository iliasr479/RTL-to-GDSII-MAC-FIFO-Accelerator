#!/usr/bin/env bash
# =====================================================================
# density_or.sh - OpenROAD density optimisation at the Cadence optimum
# constraints (100 MHz, in 2.0, out 0.1), slow corner, ABC area.
#  A) core-only 16-bit: CORE_UTILIZATION 40..95 %  (analogue of Cadence
#     Table II die compression)
#  B) pad ring 16-bit: die 2400 um (near the 83-pad minimum) with the
#     core shrunk to 20/40/60 % utilisation inside the ring
# Every run = full RTL->GDS. Metrics -> $MAC_WORK/density
# usage: bash density_or.sh [parallel_jobs]
#        DENS_JOBS="core 90 0.02\npads 85 0.02" bash density_or.sh   (custom list)
# =====================================================================
PAR=${1:-3}
WIN=${MAC_WORK:-$HOME/mac_openroad}
FLOW=$HOME/OpenROAD-flow-scripts/flow
IMAGE=openroad/orfs:latest
OUT=$WIN/density; mkdir -p "$OUT" "$FLOW/sweep_out"
cp "$WIN/orfs_run.sh" "$WIN/save_image.tcl" "$WIN/render_gds.py" "$HOME/mac_or/"; chmod +x "$HOME/mac_or/orfs_run.sh"
cp "$WIN/save_image.tcl" "$WIN/render_gds.py" "$FLOW/"
for d in mac_core mac_pads16; do
  cp "$WIN/or_design/src/$d/"* "$FLOW/designs/src/$d/"
  cp "$WIN/or_design/ihp-sg13g2/$d/config.mk" "$WIN/or_design/ihp-sg13g2/$d/constraint.sdc" "$FLOW/designs/ihp-sg13g2/$d/"
done
cp "$WIN/or_design/ihp-sg13g2/mac_pads16/pad.tcl" "$FLOW/designs/ihp-sg13g2/mac_pads16/"

cat > "$HOME/mac_or/dens_point.sh" <<'PT'
#!/usr/bin/env bash
# dens_point.sh <core|pads> <util%> [place_density_lb_addon]
KIND=$1; U=$2; ADD=${3:-0.20}; EXTRA="${*:4}"; SUF=""; [ -n "$EXTRA" ] && SUF=_p0
WIN=${MAC_WORK:-$HOME/mac_openroad}; FLOW=$HOME/OpenROAD-flow-scripts/flow; IMAGE=openroad/orfs:latest
if [ "$KIND" = core ]; then
  D=mac_core; V=dens_core_u$U$SUF
  set -- MAC_W=16 CORE_UTILIZATION=$U PLACE_DENSITY_LB_ADDON=$ADD $EXTRA
elif [ "$KIND" = chip ]; then
  # smallest pad-limited chip: U = die size (um); core = whole area inside the pad ring
  D=mac_pads16; V=chip_die$U$SUF
  C1=$(awk -v d=$U 'BEGIN{printf "%.1f", d-360}')
  set -- "DIE_AREA=0.0 0.0 $U.0 $U.0" "CORE_AREA=360.0 360.0 $C1 $C1" PLACE_DENSITY_LB_ADDON=$ADD $EXTRA
else
  D=mac_pads16; V=dens_pads_u$U$SUF
  # synth std-cell area of the pad design ~36453 um2 -> square core for target U, centred in a 2400 um die
  S=$(awk -v u=$U 'BEGIN{printf "%.2f", sqrt(36453/(u/100))}')
  C0=$(awk -v s=$S 'BEGIN{printf "%.2f", 1200-s/2}'); C1=$(awk -v s=$S 'BEGIN{printf "%.2f", 1200+s/2}')
  set -- "DIE_AREA=0.0 0.0 2400.0 2400.0" "CORE_AREA=$C0 $C0 $C1 $C1" PLACE_DENSITY_LB_ADDON=$ADD $EXTRA
fi
O=$WIN/density/$V
[ -f "$O/STATUS" ] && grep -q '^OK' "$O/STATUS" && { echo "skip $V"; exit 0; }
for x in results logs reports objects; do rm -rf "$FLOW/$x/ihp-sg13g2/$D/$V"; done
S0=$(date +%s)
"$HOME/mac_or/orfs_run.sh" DESIGN_CONFIG=./designs/ihp-sg13g2/$D/config.mk FLOW_VARIANT=$V ABC_AREA=1 "$@" \
   > "$FLOW/sweep_out/$V.out" 2>&1
RC=$?; T=$(( $(date +%s)-S0 ))
rm -rf "$O"; mkdir -p "$O/images"
cp -r "$FLOW/logs/ihp-sg13g2/$D/$V" "$O/logs" 2>/dev/null
cp -r "$FLOW/reports/ihp-sg13g2/$D/$V" "$O/reports" 2>/dev/null
tail -60 "$FLOW/sweep_out/$V.out" > "$O/make_tail.txt"
R=results/ihp-sg13g2/$D/$V
if [ $RC = 0 ]; then
  for st in 2_floorplan 6_final; do
    docker run --rm -u "$(id -u):$(id -g)" -e QT_QPA_PLATFORM=offscreen -e ODB=/OpenROAD-flow-scripts/flow/$R/$st.odb \
      -e PNG=/OpenROAD-flow-scripts/flow/$R/img_$st.png -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE \
      bash -c "source ../env.sh >/dev/null 2>&1; timeout 180 openroad -gui -no_splash save_image.tcl" > /dev/null 2>&1
    cp "$FLOW/$R/img_$st.png" "$O/images/" 2>/dev/null
  done
  docker run --rm -u "$(id -u):$(id -g)" -v "$FLOW:/OpenROAD-flow-scripts/flow" -w /OpenROAD-flow-scripts/flow $IMAGE \
    bash -c "source ../env.sh >/dev/null 2>&1; timeout 600 python3 render_gds.py $R/6_final.gds $R/img_gds.png" > /dev/null 2>&1
  cp "$FLOW/$R/img_gds.png" "$O/images/" 2>/dev/null
  echo "OK ${T}s" > "$O/STATUS"
else
  echo "FAIL rc=$RC ${T}s" > "$O/STATUS"
fi
rm -rf "$FLOW/objects/ihp-sg13g2/$D/$V"
echo "$(date +%H:%M:%S) $V -> $(cat "$O/STATUS")"
PT
chmod +x "$HOME/mac_or/dens_point.sh"

JOBS=$HOME/mac_or/dens_jobs.txt; : > "$JOBS"
if [ -n "$DENS_JOBS" ]; then echo -e "$DENS_JOBS" > "$JOBS"; else
for U in 40 50 60 70 75 80 85 90 95; do echo "core $U" >> "$JOBS"; done
for U in 20 40 60; do echo "pads $U" >> "$JOBS"; done
fi
echo "===== $(date +%H:%M:%S) density runs: $(wc -l < "$JOBS") (parallel $PAR)"
xargs -P "$PAR" -L1 bash "$HOME/mac_or/dens_point.sh" < "$JOBS"
echo "===== $(date +%H:%M:%S) DENSITY_DONE"
