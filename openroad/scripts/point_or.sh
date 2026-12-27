#!/usr/bin/env bash
# point_or.sh W MODE A V PERIOD IN OUT  -> one ORFS run (synth+floorplan+place)
W=$1; MODE=$2; A=$3; V=$4; T=$5; IN=$6; OUT=$7
WIN=${MAC_WORK:-$HOME/mac_openroad}
FLOW=$HOME/OpenROAD-flow-scripts/flow
STRAT=speed; [ "$A" = 1 ] && STRAT=area
TAG=w${W}_${MODE}_${STRAT}_${V}
DST=$WIN/or_runs/$TAG
[ -f "$DST/STATUS" ] && grep -q '^OK' "$DST/STATUS" && { echo "skip $TAG (done)"; exit 0; }

SDCDIR=$FLOW/designs/ihp-sg13g2/mac_core/sdc; mkdir -p "$SDCDIR" "$FLOW/sweep_out"
cat > "$SDCDIR/$TAG.sdc" <<SDC
# $TAG : period=$T ns  input_delay=$IN ns  output_delay=$OUT ns  (Cadence sweep values)
create_clock -name func_clk -period $T -waveform [list 0 [expr {$T/2.0}]] [get_ports clk]
set_false_path -from [get_ports rst_n]
set_input_delay  $IN  -clock func_clk [get_ports {valid_in clear_acc ready_out a[*] b[*]}]
set_output_delay $OUT -clock func_clk [get_ports {ready_in valid_out result[*]}]
SDC

EXTRA=""; [ "$A" = 1 ] && EXTRA="ABC_AREA=1"
S=$(date +%s)
"$HOME/mac_or/orfs_run.sh" DESIGN_CONFIG=./designs/ihp-sg13g2/mac_core/config.mk \
   MAC_W=$W FLOW_VARIANT=$TAG \
   SDC_FILE=/OpenROAD-flow-scripts/flow/designs/ihp-sg13g2/mac_core/sdc/$TAG.sdc \
   $EXTRA place > "$FLOW/sweep_out/$TAG.out" 2>&1
RC=$?
rm -rf "$DST"; mkdir -p "$DST"
cp -r "$FLOW/reports/ihp-sg13g2/mac_core/$TAG" "$DST/reports" 2>/dev/null
cp -r "$FLOW/logs/ihp-sg13g2/mac_core/$TAG"    "$DST/logs"    2>/dev/null
tail -60 "$FLOW/sweep_out/$TAG.out" > "$DST/make_tail.txt"
cp "$SDCDIR/$TAG.sdc" "$DST/"
# free disk: big design databases not needed for the sweep metrics
rm -rf "$FLOW/results/ihp-sg13g2/mac_core/$TAG" "$FLOW/objects/ihp-sg13g2/mac_core/$TAG"
[ $RC = 0 ] && echo "OK $(( $(date +%s)-S ))s" > "$DST/STATUS" || echo "FAIL rc=$RC" > "$DST/STATUS"
echo "$(date +%H:%M:%S) $TAG -> $(cat "$DST/STATUS")"
