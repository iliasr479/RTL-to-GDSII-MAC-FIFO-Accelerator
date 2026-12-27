#!/usr/bin/env python3
"""pick_opt.py MODE W S T [IN] -> prints the optimum delay of one sweep.
Rule: minimum P*A among points with setup slack >= 0, with a noise tie-break:
all points whose P*A is within TOL (0.5%) of that minimum are treated as equal,
and the least restrictive one (smallest delay = largest interface margin) is chosen.
If no point meets timing, the point with the largest slack is returned."""
TOL = 0.005
import sys, glob, json, os, re
MODE, W, S, T = sys.argv[1:5]; IN = sys.argv[5] if len(sys.argv) > 5 else None
root = os.path.join(os.environ.get("MAC_WORK", os.path.expanduser("~/mac_openroad")), "opt_runs")
pat = f"o_w{W}_{S}_in_T{T}_i*_o0.6" if MODE == "in" else f"o_w{W}_{S}_out_T{T}_i{IN}_o*"
pts = []
for d in glob.glob(os.path.join(root, pat)):
    try:
        if not open(d + "/STATUS").read().startswith("OK"): continue
        m = json.load(open(d + "/logs/3_5_place_dp.json"))
    except Exception: continue
    v = float(re.search(r"_i([0-9.]+)_o0\.6$", d).group(1) if MODE == "in" else re.search(r"_o([0-9.]+)$", d).group(1))
    P = m["detailedplace__power__total"]; A = m["detailedplace__design__instance__area__stdcell"]; ws = m["detailedplace__timing__setup__ws"]
    pts.append((v, P * A, ws))
ok = [p for p in pts if p[2] >= 0]
if ok:
    mn = min(p[1] for p in ok)
    near = [p for p in ok if p[1] <= mn * (1 + TOL)]
    best = min(near, key=lambda p: p[0])
else:
    best = max(pts, key=lambda p: p[2])
print(f"{best[0]:g}")
sys.stderr.write(f"{MODE} w{W} {S} T={T}: {len(pts)} pts, {len(ok)} meet timing -> {best[0]:g} (PAP={best[1]:.4g}, ws={best[2]:.3f}){'' if ok else ' [NO FEASIBLE POINT]'}\n")
