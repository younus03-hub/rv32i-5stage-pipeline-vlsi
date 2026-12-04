#!/usr/bin/env python3
"""Compare two OpenLane metrics.json files (baseline vs new run).
usage: compare_runs.py baseline_metrics.json new_metrics.json [--md table.md]
Exit code 1 if the new run has any DRC/LVS/antenna violation or negative slack."""
import json, re, sys

base = json.load(open(sys.argv[1])); new = json.load(open(sys.argv[2]))
md_path = sys.argv[sys.argv.index('--md') + 1] if '--md' in sys.argv else None

def fmt(v):
    return f"{v:,.0f}" if abs(v) >= 1000 else f"{v:.4g}"

def get(d, k):
    v = d.get(k)
    return None if v is None else float(v)

# (label, key, unit-scale, unit, better, must_be_zero)
ROWS = [
 ("Standard-cell instances", "design__instance__count", 1, "", "lower", False),
 ("Instance area", "design__instance__area", 1, " um2", "lower", False),
 ("Total power (default activity)", "power__total", 1000, " mW", "lower", False),
 ("Worst setup slack (all corners)", "timing__setup__ws", 1, " ns", "higher", False),
 ("Worst hold slack (all corners)", "timing__hold__ws", 1, " ns", "higher", False),
 ("Route DRC errors", "route__drc_errors", 1, "", "lower", True),
 ("Magic DRC errors", "magic__drc_error__count", 1, "", "lower", True),
 ("KLayout DRC errors", "klayout__drc_error__count", 1, "", "lower", True),
 ("LVS device differences", "design__lvs_device_difference__count", 1, "", "lower", True),
 ("Antenna violating nets", "antenna__violating__nets", 1, "", "lower", True),
 ("Antenna violating pins", "antenna__violating__pins", 1, "", "lower", True),
]
for kind in ("setup", "hold"):
    corners = sorted({m.group(1) for k in list(base) + list(new)
                      for m in [re.match(rf"timing__{kind}__ws__corner:(.+)$", k)] if m})
    for c in corners:
        ROWS.append((f"{kind.capitalize()} slack @ {c}", f"timing__{kind}__ws__corner:{c}", 1, " ns", "higher", False))

lines, hard_fail = [], False
hdr = f"{'metric':38s} {'baseline':>14s} {'new':>14s} {'delta':>12s}  verdict"
lines.append(hdr); lines.append('-' * len(hdr))
for label, key, scale, unit, better, zero in ROWS:
    b, n = get(base, key), get(new, key)
    if b is None and n is None: continue
    if b is None or n is None:
        lines.append(f"{label:38s} {'n/a' if b is None else fmt(b*scale):>14s} {'n/a' if n is None else fmt(n*scale):>14s} {'':>12s}  missing key"); continue
    d = (n - b) * scale
    if zero: verdict = "OK" if n == 0 else "FAIL (must be 0)"
    elif better == "higher": verdict = "better" if n > b else ("same" if n == b else "worse")
    else: verdict = "better" if n < b else ("same" if n == b else "worse")
    if zero and n != 0: hard_fail = True
    if better == "higher" and n < 0: verdict = "FAIL (negative slack)"; hard_fail = True
    pct = f" ({(n-b)/b*100:+.2f}%)" if (b not in (0, None) and not zero and 'slack' not in label.lower()) else ""
    lines.append(f"{label:38s} {fmt(b*scale):>14s} {fmt(n*scale):>14s} {d:>+12.4g}{pct}  {verdict}")
print('\n'.join(lines))
if md_path:
    with open(md_path, 'w') as f:
        f.write('| metric | baseline | new | delta | verdict |\n|---|---|---|---|---|\n')
        for label, key, scale, unit, better, zero in ROWS:
            b, n = get(base, key), get(new, key)
            if b is None or n is None: continue
            f.write(f"| {label} | {b*scale:.6g}{unit} | {n*scale:.6g}{unit} | {(n-b)*scale:+.4g} | "
                    f"{'OK' if (zero and n==0) else ('FAIL' if zero else ('better' if (n>b if better=='higher' else n<b) else ('same' if n==b else 'worse')))} |\n")
    print('wrote', md_path)
sys.exit(1 if hard_fail else 0)
