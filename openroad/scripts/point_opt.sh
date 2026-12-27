#!/usr/bin/env bash
# point_opt.sh W STRAT MODE T IN OUT -> one post-placement ORFS run for the per-width optimum flow
W=$1; S=$2; MODE=$3; T=$4; IN=$5; OUT=$6
WIN=${MAC_WORK:-$HOME/mac_openroad}; FLOW=$HOME/OpenROAD-flow-scripts/flow
TAG=o_w${W}_${S}_${MODE}_T${T}_i${IN}_o${OUT}
DST=$WIN/opt_runs/$TAG
[ -f "$DST/STATUS" ] && grep -q '^OK' "$DST/STATUS" && { echo "skip $TAG"; exit 0; }
SDCDIR=$FLOW/designs/ihp-sg13g2/mac_core/sdc; mkdir -p "$SDCDIR" "$FLOW/sweep_out"
cat > "$SDCDIR/$TAG.sdc" <<SDC
create_clock -name func_clk -period $T -waveform [list 0 [expr {$T/2.0}]] [get_ports clk]
set_false_path -from [get_ports rst_n]
set_input_delay  $IN  -clock func_clk [get_ports {valid_in clear_acc ready_out a[*] b[*]}]
set_output_delay $OUT -clock func_clk [get_ports {ready_in valid_out result[*]}]
SDC
EXTRA=""; [ "$S" = area ] && EXTRA="ABC_AREA=1"
S0=$(date +%s)
"$HOME/mac_or/orfs_run.sh" DESIGN_CONFIG=./designs/ihp-sg13g2/mac_core/config.mk MAC_W=$W FLOW_VARIANT=$TAG \
   SDC_FILE=/OpenROAD-flow-scripts/flow/designs/ihp-sg13g2/mac_core/sdc/$TAG.sdc $EXTRA place > "$FLOW/sweep_out/$TAG.out" 2>&1
RC=$?
rm -rf "$DST"; mkdir -p "$DST"
cp -r "$FLOW/logs/ihp-sg13g2/mac_core/$TAG" "$DST/logs" 2>/dev/null
cp -r "$FLOW/reports/ihp-sg13g2/mac_core/$TAG" "$DST/reports" 2>/dev/null
tail -40 "$FLOW/sweep_out/$TAG.out" > "$DST/make_tail.txt"
rm -rf "$FLOW/results/ihp-sg13g2/mac_core/$TAG" "$FLOW/objects/ihp-sg13g2/mac_core/$TAG"
[ $RC = 0 ] && echo "OK $(( $(date +%s)-S0 ))s" > "$DST/STATUS" || echo "FAIL rc=$RC" > "$DST/STATUS"
echo "$(date +%H:%M:%S) $TAG -> $(cat "$DST/STATUS")"
