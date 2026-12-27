#!/usr/bin/env python3
"""extract_plot_or.py - OpenROAD sweep -> CSV (same columns as Cadence) + plots.
Reads or_runs/<tag>/logs/*.json  (post detailed-placement metrics).
usage: python3 extract_plot_or.py <mac_openroad_dir> [widths...]"""
import json, os, sys, csv, glob, math
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = sys.argv[1] if len(sys.argv) > 1 else "."
WIDTHS = sys.argv[2:] or ["8", "16", "32"]
RUNS, OUT = os.path.join(ROOT, "or_runs"), os.path.join(ROOT, "or_results")
os.makedirs(OUT, exist_ok=True)
STRATS = ["speed", "area"]
STYLE = {"speed": dict(color="red", ls="-", marker="o", mfc="none", ms=7, lw=1.6, label="ABC speed"),
         "area":  dict(color="blue", ls="--", marker="s", mfc="none", ms=7, lw=1.6, label="ABC area")}

def jload(p):
    try: return json.load(open(p))
    except Exception: return {}

def collect(w, mode):
    rows = []
    for d in glob.glob(os.path.join(RUNS, f"w{w}_{mode}_*")):
        st = open(os.path.join(d, "STATUS")).read() if os.path.exists(os.path.join(d, "STATUS")) else ""
        if not st.startswith("OK"): continue
        tag = os.path.basename(d); _, _, strat, x = tag.split("_", 3)
        dp = jload(os.path.join(d, "logs", "3_5_place_dp.json"))
        sy = jload(os.path.join(d, "logs", "1_synth.json"))
        g = lambda k: dp.get("detailedplace__" + k)
        if g("power__total") is None: continue
        rows.append(dict(effort=strat, x=float(x),
            leak_uW=g("power__leakage__total")*1e6, internal_uW=g("power__internal__total")*1e6,
            switching_uW=g("power__switching__total")*1e6, total_uW=g("power__total")*1e6,
            area_um2=g("design__instance__area__stdcell"), slack_ps=g("timing__setup__ws")*1000,
            cells=g("design__instance__count__stdcell"),
            synth_area_um2=sy.get("synth__design__instance__area__stdcell"),
            synth_cells=sy.get("synth__design__instance__count__stdcell")))
    rows.sort(key=lambda r: (r["effort"], r["x"]))
    return rows

def write_csv(rows, fn):
    if not rows: return
    with open(fn, "w", newline="") as f:
        wr = csv.DictWriter(f, fieldnames=list(rows[0].keys())); wr.writeheader(); wr.writerows(rows)

def ser(rows, s, xf, yf):
    pts = [(xf(r), yf(r)) for r in rows if r["effort"] == s]
    pts.sort(); return [p[0] for p in pts], [p[1] for p in pts]

def fig(rows, xf, yf, xl, yl, title, fn, zero=False):
    plt.figure(figsize=(6.4, 4.6))
    for s in STRATS:
        x, y = ser(rows, s, xf, yf)
        if x: plt.plot(x, y, **STYLE[s])
    if zero: plt.axhline(0, color="k", lw=1.0, ls=":")
    plt.xlabel(xl); plt.ylabel(yl); plt.title(title); plt.grid(alpha=0.3); plt.legend()
    plt.tight_layout(); plt.savefig(fn, dpi=300); plt.close()

def best(rows, key):
    out = {}
    for s in STRATS:
        c = [r for r in rows if r["effort"] == s and r["slack_ps"] >= 0]
        if c: out[s] = min(c, key=key)
    return out

summary = []
for w in WIDTHS:
    pd = os.path.join(OUT, f"plots_{w}bit"); os.makedirs(pd, exist_ok=True)
    # ---- 4.2 clock
    r = collect(w, "clk"); write_csv(r, os.path.join(OUT, f"or_clk_{w}bit.csv"))
    if r:
        f = lambda q: 1.0 / q["x"]
        t = f"OpenROAD {w}-bit: "
        fig(r, f, lambda q: q["total_uW"], "Frequency (GHz)", "Total power (µW)", t+"power vs frequency", f"{pd}/4_2a_power_vs_freq.png")
        fig(r, f, lambda q: q["area_um2"], "Frequency (GHz)", "Cell area (µm²)", t+"area vs frequency", f"{pd}/4_2b_area_vs_freq.png")
        fig(r, f, lambda q: q["total_uW"]/1000*q["area_um2"]*q["x"], "Frequency (GHz)", "P·A·T (mW·µm²·ns)", t+"PAT vs frequency", f"{pd}/4_2c_PAT_vs_freq.png")
        fig(r, f, lambda q: q["slack_ps"], "Frequency (GHz)", "Worst setup slack (ps)", t+"slack vs frequency", f"{pd}/4_2d_slack_vs_freq.png", zero=True)
        for s, q in best(r, lambda q: q["total_uW"]/1000*q["area_um2"]*q["x"]).items():
            summary.append(f"{w}-bit clk  {s:5s}: min PAT at T={q['x']:g} ns  P={q['total_uW']:.1f} uW  A={q['area_um2']:.0f} um2  slack={q['slack_ps']:.0f} ps")
    # ---- 4.3 / 4.4 delays
    for mode, lab in (("in", "Input delay (ns)"), ("out", "Output delay (ns)")):
        r = collect(w, mode); write_csv(r, os.path.join(OUT, f"or_{mode}_{w}bit.csv"))
        if not r: continue
        n = "4_3" if mode == "in" else "4_4"; t = f"OpenROAD {w}-bit: "
        fig(r, lambda q: q["x"], lambda q: q["area_um2"], lab, "Cell area (µm²)", t+"area", f"{pd}/{n}a_area.png")
        fig(r, lambda q: q["x"], lambda q: q["total_uW"], lab, "Total power (µW)", t+"power", f"{pd}/{n}b_power.png")
        fig(r, lambda q: q["x"], lambda q: q["total_uW"]/1000*q["area_um2"], lab, "P·A (mW·µm²)", t+"PAP", f"{pd}/{n}c_PAP.png")
        fig(r, lambda q: q["x"], lambda q: q["slack_ps"], lab, "Worst setup slack (ps)", t+"slack", f"{pd}/{n}d_slack.png", zero=True)
        for s, q in best(r, lambda q: q["total_uW"]*q["area_um2"]).items():
            summary.append(f"{w}-bit {mode:3s}  {s:5s}: min PAP at {q['x']:g} ns  P={q['total_uW']:.1f} uW  A={q['area_um2']:.0f} um2  slack={q['slack_ps']:.0f} ps")
open(os.path.join(OUT, "optimum_summary.txt"), "w").write("\n".join(summary) + "\n")
print("\n".join(summary))
