#!/usr/bin/env python3
"""Summary of tools/jp/bgb_boot_fuzz.py: one row per family and a total.

usage: boot_fuzz_report.py results.csv [summary.csv]
Columns: saves; title = the title screen on the first power-on (menu = of these, the main menu after Start); factory = the factory calibration
instead (blank calibration record), title_2nd = of these, the title at the next power-on; not_booted = neither; the time of the save check
(02:442C to 0A:6A52, ms) and of the title (s after 00:0150), least to most."""
import sys, csv
R = list(csv.DictReader(open(sys.argv[1]))); fams = list(dict.fromkeys(r['family'] for r in R)); H = 'family saves title menu factory title_2nd not_booted check_ms title_s'.split(); T = [H]
from bgb_boot_fuzz import FAMILIES
for f in [f for f in FAMILIES if f in fams] + ['total']:
    q = [r for r in R if f in ('total', r['family'])]; n = lambda *k: sum(r['result'] in k for r in q)
    rng = lambda k, s: s % (min(float(r[k]) for r in q if r[k]), max(float(r[k]) for r in q if r[k]))
    T.append([f, len(q), n('menu', 'title'), n('menu'), n('factory'), sum(r['second_boot'] == 'title' for r in q), n('FAILED', 'no_run'), rng('check_ms', '%.0f-%.0f'), rng('title_s', '%.1f-%.1f')])
if len(sys.argv) > 2: csv.writer(open(sys.argv[2], 'w', newline=''), lineterminator='\n').writerows(T)
for r in T: print('| ' + ' | '.join(str(x) for x in r) + ' |')
