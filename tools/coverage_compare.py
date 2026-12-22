#!/usr/bin/env python3
"""Old runs against new runs of one ROM (docs §13.9): which traced code only one of them executed, routine by routine.

  tools/coverage_compare.py TAG OLD.npz[,OLD2.npz...] NEW.npz [--out roms/<folder>/trace/coverage_compare_<tag>.csv]

OLD: the merged runs before (the old synthetic picture, each ROM's own recipe); NEW: the one recipe with the sensor model
(coverage/tools/rerun_rom.py + tools/sensor_model_scenarios.py). Counts the code bytes of the static trace executed by each (every run: key ex of OLD, fex of
a recipe file of tools/coverage_publish.py; and, when both files have it, joypad and SRAM only: oex of OLD, ex of the recipe), and lists every label of disasm/sym_names_<tag>.csv whose code only one of them ran, with the bytes: the old-only labels are the
conditions the new set is missing (coverage/save_conditions.md), or code that only the old synthetic picture reached.
"""
import argparse, csv, json, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
F = dict(jp=('jp_rev_a', 'jp'), us=('us_eu', 'us'), gold=('gold', 'gold'), kitty=('hello_kitty', 'kitty'), proto=('prototype_debagame', 'proto'))
ap = argparse.ArgumentParser(); ap.add_argument('tag', choices=list(F)); ap.add_argument('old'); ap.add_argument('new'); ap.add_argument('--out'); a = ap.parse_args()
d, t = F[a.tag]; R = os.path.join(REPO, 'roms', d)
out = a.out or os.path.join(R, 'trace', 'coverage_compare_%s.csv' % a.tag)
def flat(b, ad): return ad if b == 0 and ad < 0x4000 else b * 0x4000 + (ad - 0x4000)
tr = json.load(open(os.path.join(R, 'trace', 'trace_%s.json' % t)))
code = np.zeros(1 << 20, bool)
for k, n in tr['code'].items():
    b, ad = (int(x, 16) for x in k.split(':')); o = flat(b, ad); code[o:o + max(0, n)] = True
olds = [np.load(f) for f in a.old.split(',')]; zo, zn = olds[0], np.load(a.new)
O = np.any([z['ex'] != 0 for z in olds], axis=0); N = (zn['fex'] if 'fex' in zn.files else zn['ex']) != 0          # every run, forced ones included (a recipe file: fex)
Oo = (zo['oex'] if 'oex' in zo.files else None); No = zn['ex'] != 0 if 'fex' in zn.files else (zn['oex'] != 0 if 'oex' in zn.files else None)   # joypad and SRAM only
both, oo, nn = (code & O & N).sum(), (code & O & ~N).sum(), (code & N & ~O).sum()
labs = sorted(((int(r['bank'], 16), int(r['addr'], 16), r['name']) for r in csv.DictReader(open(os.path.join(R, 'disasm', 'sym_names_%s.csv' % t))) if r['name'] != '-'), key=lambda x: flat(x[0], x[1]))
rows = []
for i, (b, ad, nm) in enumerate(labs):
    s = flat(b, ad); e = flat(*labs[i + 1][:2]) if i + 1 < len(labs) and labs[i + 1][0] == b else (0x4000 if b == 0 else flat(b, 0x8000))
    if e <= s: continue
    m = code[s:e]
    if not m.any(): continue
    a1, a2 = int((m & O[s:e] & ~N[s:e]).sum()), int((m & N[s:e] & ~O[s:e]).sum())
    if a1 or a2: rows.append(['%02X:%04X' % (b, ad), nm, int(m.sum()), int((m & O[s:e]).sum()), int((m & N[s:e]).sum()), a1, a2])
with open(out, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['label_at', 'name', 'code_bytes', 'old_executed', 'new_executed', 'old_only', 'new_only']); w.writerows(rows)
org = ''
if Oo is not None and No is not None:
    Oo = Oo != 0; org = '; joypad and SRAM only: old %.1f %%, new %.1f %% (old only %d, new only %d)' % (100 * (code & Oo).sum() / code.sum(), 100 * (code & No).sum() / code.sum(), (code & Oo & ~No).sum(), (code & No & ~Oo).sum())
print('coverage_compare %s: traced code %d bytes; every run: executed by both %d, old only %d, new only %d; old %.1f %%, new %.1f %%%s; %d labels differ -> %s'
      % (a.tag, code.sum(), both, oo, nn, 100 * (code & O).sum() / code.sum(), 100 * (code & N).sum() / code.sum(), org, len(rows), os.path.relpath(out, REPO)))
