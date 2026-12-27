#!/usr/bin/env bash
# =====================================================================
# sweep_or.sh - OpenROAD (ORFS, IHP SG13G2) version of the Cadence
#               Sec 4.2/4.3/4.4 sweeps.  SAME points and fixed values
#               as the Cadence sweep_8bit.sh:
#   clk : T = 2 3 4 5 10 12 15 20 50 100 ns, in = 0.4, out = 0.6
#   in  : T = 10, in  = 10 x {0.01 .. 0.96},      out = 0.6
#   out : T = 10, in  = 2.0, out = 10 x {0.01 .. 0.76}
# Cadence "effort" low/medium/high  ->  Yosys ABC  speed / area
# usage: bash sweep_or.sh ["16 8 32"] ["clk in out"] [parallel_jobs]
# Resumable: finished points are skipped if you run it again.
# =====================================================================
WIDTHS=${1:-"16 8 32"}; MODES=${2:-"clk in out"}; PAR=${3:-3}
WIN=${MAC_WORK:-$HOME/mac_openroad}
FLOW=$HOME/OpenROAD-flow-scripts/flow
PERIOD_OPT=10; IDELAY_OPT=2.0; CLK_IN=0.4; CLK_OUT=0.6
STRATS="0 1"

# ---- install / refresh design + scripts
mkdir -p "$HOME/mac_or" "$FLOW/designs/src/mac_core" "$FLOW/designs/ihp-sg13g2/mac_core"
cp "$WIN/orfs_run.sh" "$WIN/point_or.sh" "$HOME/mac_or/"; chmod +x "$HOME/mac_or/"*.sh
cp "$WIN/or_design/src/mac_core/mac_unit.v"       "$FLOW/designs/src/mac_core/"
cp "$WIN/or_design/ihp-sg13g2/mac_core/config.mk" "$FLOW/designs/ihp-sg13g2/mac_core/"
mkdir -p "$WIN/or_runs"

# ---- build job list
JOBS=$HOME/mac_or/jobs.txt; : > "$JOBS"
for W in $WIDTHS; do for MODE in $MODES; do
  case $MODE in
    clk) LIST="2 3 4 5 10 12 15 20 50 100" ;;
    in)  LIST=$(for f in 0.01 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.85 0.9 0.92 0.94 0.96; do awk -v p=$PERIOD_OPT -v f=$f 'BEGIN{printf "%g ",p*f}'; done) ;;
    out) LIST=$(for f in 0.01 0.1 0.2 0.3 0.4 0.5 0.6 0.65 0.7 0.72 0.74 0.76; do awk -v p=$PERIOD_OPT -v f=$f 'BEGIN{printf "%g ",p*f}'; done) ;;
  esac
  for A in $STRATS; do for V in $LIST; do
    case $MODE in
      clk) echo "$W $MODE $A $V $V $CLK_IN $CLK_OUT" ;;
      in)  echo "$W $MODE $A $V $PERIOD_OPT $V $CLK_OUT" ;;
      out) echo "$W $MODE $A $V $PERIOD_OPT $IDELAY_OPT $V" ;;
    esac >> "$JOBS"
  done; done
done; done
TOTAL=$(wc -l < "$JOBS")
echo "===== $(date +%H:%M:%S) sweep start: $TOTAL runs, widths=[$WIDTHS] modes=[$MODES] parallel=$PAR"

# ---- first job alone (a normal 10 ns point): if the flow is broken, stop here
FIRSTLINE=$(grep -m1 ' clk 0 10 ' "$JOBS" || head -1 "$JOBS")
echo "$FIRSTLINE" | xargs -L1 bash "$HOME/mac_or/point_or.sh"
FIRST=$(echo "$FIRSTLINE" | awk '{s=($3==1)?"area":"speed"; print "w"$1"_"$2"_"s"_"$4}')
grep -q '^OK' "$WIN/or_runs/$FIRST/STATUS" || { echo "[ERROR] first run failed -> see $WIN/or_runs/$FIRST/make_tail.txt"; exit 1; }
echo "[OK] first run passed, starting the rest"

grep -vxF "$FIRSTLINE" "$JOBS" | xargs -P "$PAR" -L1 bash "$HOME/mac_or/point_or.sh"
echo "===== $(date +%H:%M:%S) SWEEP_DONE  OK=$(grep -l '^OK' $WIN/or_runs/*/STATUS | wc -l)  FAIL=$(grep -l '^FAIL' $WIN/or_runs/*/STATUS | wc -l)"
