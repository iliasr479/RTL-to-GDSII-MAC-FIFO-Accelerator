#!/usr/bin/env bash
# =====================================================================
# opt_flow.sh - per-width, per-strategy optimum flow (Cadence sequential method)
#   1) T_opt  : from the finished clock sweep (min P*A*T, slack >= 0)
#   2) input-delay sweep at T_opt (out = 0.6)        -> in_opt  (min P*A, slack>=0)
#   3) output-delay sweep at T_opt, in_opt           -> out_opt (min P*A, slack>=0)
#   4) full RTL->GDS (core only) at (T_opt, in_opt, out_opt)
#   5) 16-bit pad-ring chip (2320 um) at its optimum, both strategies
# Sweep points = Cadence fractions of T_opt. Resumable.
# usage: bash opt_flow.sh [parallel_jobs]
# =====================================================================
PAR=${1:-3}
WIN=${MAC_WORK:-$HOME/mac_openroad}; FLOW=$HOME/OpenROAD-flow-scripts/flow; IMAGE=openroad/orfs:latest
mkdir -p "$HOME/mac_or" "$WIN/opt_runs" "$WIN/opt_final" "$FLOW/sweep_out"
cp "$WIN/orfs_run.sh" "$WIN/point_opt.sh" "$WIN/pick_opt.py" "$HOME/mac_or/"; chmod +x "$HOME/mac_or/"*.sh
for d in mac_core mac_pads16; do
  cp "$WIN/or_design/src/$d/"* "$FLOW/designs/src/$d/"
  cp "$WIN/or_design/ihp-sg13g2/$d/config.mk" "$FLOW/designs/ihp-sg13g2/$d/"
done
cp "$WIN/or_design/ihp-sg13g2/mac_pads16/pad.tcl" "$FLOW/designs/ihp-sg13g2/mac_pads16/"

# ---- step 1: clock optimum from the clock sweep (or_results/optimum_summary.txt)
COMBOS="8:speed:10 8:area:10 16:speed:12 16:area:10 32:speed:20 32:area:15"
INF="0.01 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.85 0.9 0.92 0.94 0.96"
OUTF="0.01 0.1 0.2 0.3 0.4 0.5 0.6 0.65 0.7 0.72 0.74 0.76"
PICKS=$WIN/opt_runs/picks.txt
echo "===== $(date +%H:%M:%S) per-width optimum flow, parallel=$PAR" | tee "$WIN/opt_runs/progress.txt"

# ---- step 2: input-delay sweeps
J=$HOME/mac_or/opt_jobs.txt; : > "$J"
for c in $COMBOS; do IFS=: read W S T <<< "$c"
  for f in $INF; do echo "$W $S in $T $(awk -v t=$T -v f=$f 'BEGIN{printf "%g",t*f}') 0.6" >> "$J"; done; done
echo "== input sweeps: $(wc -l < "$J") runs" | tee -a "$WIN/opt_runs/progress.txt"
xargs -P "$PAR" -L1 bash "$HOME/mac_or/point_opt.sh" < "$J"

# ---- step 3: output-delay sweeps at in_opt
: > "$J"; : > "$PICKS"
for c in $COMBOS; do IFS=: read W S T <<< "$c"
  I=$(python3 "$HOME/mac_or/pick_opt.py" in $W $S $T 2>>"$WIN/opt_runs/progress.txt")
  echo "$W $S $T $I" >> "$PICKS"
  for f in $OUTF; do echo "$W $S out $T $I $(awk -v t=$T -v f=$f 'BEGIN{printf "%g",t*f}')" >> "$J"; done; done
echo "== output sweeps: $(wc -l < "$J") runs" | tee -a "$WIN/opt_runs/progress.txt"
xargs -P "$PAR" -L1 bash "$HOME/mac_or/point_opt.sh" < "$J"

# ---- step 4/5: optimum points + full runs
: > "$WIN/opt_runs/optimum_points.txt"
while read W S T I; do
  O=$(python3 "$HOME/mac_or/pick_opt.py" out $W $S $T $I 2>>"$WIN/opt_runs/progress.txt")
  echo "$W $S $T $I $O" | tee -a "$WIN/opt_runs/optimum_points.txt"
done < "$PICKS"
echo "== optimum points (W strategy T in out):" | tee -a "$WIN/opt_runs/progress.txt"; cat "$WIN/opt_runs/optimum_points.txt" | tee -a "$WIN/opt_runs/progress.txt"

cat > "$HOME/mac_or/final_opt.sh" <<'FO'
#!/usr/bin/env bash
# final_opt.sh KIND W S T IN OUT   (KIND = core | chip)
K=$1; W=$2; S=$3; T=$4; IN=$5; OUT=$6
WIN=${MAC_WORK:-$HOME/mac_openroad}; FLOW=$HOME/OpenROAD-flow-scripts/flow
if [ $K = core ]; then D=mac_core; P="clk"; PI="valid_in clear_acc ready_out a[*] b[*]"; PO="ready_in valid_out result[*]"; R=rst_n
else D=mac_pads16; P="clk_pad"; PI="valid_in_pad clear_acc_pad ready_out_pad a_*_pad b_*_pad"; PO="ready_in_pad valid_out_pad result_*_pad"; R=rst_n_pad; fi
V=fin_${K}_w${W}_${S}; DST=$WIN/opt_final/$V
[ -f "$DST/STATUS" ] && grep -q '^OK' "$DST/STATUS" && { echo "skip $V"; exit 0; }
SD=$FLOW/designs/ihp-sg13g2/$D/sdc; mkdir -p "$SD"
cat > "$SD/$V.sdc" <<SDC
# $V : optimum T=$T ns, in=$IN ns, out=$OUT ns
create_clock -name func_clk -period $T -waveform [list 0 [expr {$T/2.0}]] [get_ports $P]
set_false_path -from [get_ports $R]
set_input_delay  $IN  -clock func_clk [get_ports {$PI}]
set_output_delay $OUT -clock func_clk [get_ports {$PO}]
SDC
for x in results logs reports objects; do rm -rf "$FLOW/$x/ihp-sg13g2/$D/$V"; done
A=(); [ $S = area ] && A+=(ABC_AREA=1)
[ $K = core ] && A+=(MAC_W=$W) || A+=("DIE_AREA=0.0 0.0 2320.0 2320.0" "CORE_AREA=360.0 360.0 1960.0 1960.0")
S0=$(date +%s)
"$HOME/mac_or/orfs_run.sh" DESIGN_CONFIG=./designs/ihp-sg13g2/$D/config.mk FLOW_VARIANT=$V \
   SDC_FILE=/OpenROAD-flow-scripts/flow/designs/ihp-sg13g2/$D/sdc/$V.sdc "${A[@]}" > "$FLOW/sweep_out/$V.out" 2>&1
RC=$?; TT=$(( $(date +%s)-S0 ))
rm -rf "$DST"; mkdir -p "$DST"
cp -r "$FLOW/logs/ihp-sg13g2/$D/$V" "$DST/logs" 2>/dev/null; cp -r "$FLOW/reports/ihp-sg13g2/$D/$V" "$DST/reports" 2>/dev/null
cp "$SD/$V.sdc" "$DST/"; tail -40 "$FLOW/sweep_out/$V.out" > "$DST/make_tail.txt"
rm -rf "$FLOW/objects/ihp-sg13g2/$D/$V"
[ $RC = 0 ] && echo "OK ${TT}s" > "$DST/STATUS" || echo "FAIL rc=$RC ${TT}s" > "$DST/STATUS"
echo "$(date +%H:%M:%S) $V (T=$T in=$IN out=$OUT) -> $(cat "$DST/STATUS")"
FO
chmod +x "$HOME/mac_or/final_opt.sh"
: > "$J"
while read W S T I O; do echo "core $W $S $T $I $O" >> "$J"; [ $W = 16 ] && echo "chip $W $S $T $I $O" >> "$J"; done < "$WIN/opt_runs/optimum_points.txt"
echo "== full RTL->GDS runs: $(wc -l < "$J")" | tee -a "$WIN/opt_runs/progress.txt"
xargs -P "$PAR" -L1 bash "$HOME/mac_or/final_opt.sh" < "$J"
echo "===== $(date +%H:%M:%S) OPT_FLOW_DONE" | tee -a "$WIN/opt_runs/progress.txt"
