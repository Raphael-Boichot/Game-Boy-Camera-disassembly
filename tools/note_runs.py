#!/usr/bin/env python3
"""A name's note that says no run by the keys reached the block must agree with the recipe runs (trace/cov_<tag>_recipe.npz).

  tools/note_runs.py      exit 1 and list the notes that do not (the consistency checker runs it, line `noteruns`)

The sentence is `no organic run reached it`, in the names tables of the Japanese, international and Gold ROMs. The block runs to the next name.
"""
import csv, os, sys
import numpy as np
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); bad = n = 0
for t, d in (('jp', 'jp_rev_a'), ('us', 'us_eu'), ('gold', 'gold')):
    z = np.load(os.path.join(REPO, 'roms', d, 'trace', 'cov_%s_recipe.npz' % t)); seen = (z['ex'] > 0) | (z['dr'] > 0)
    rows = []
    for r in csv.DictReader(open(os.path.join(REPO, 'roms', d, 'disasm', 'sym_names_%s.csv' % t), encoding='utf-8')):
        b, a = int(r['bank'], 16), int(r['addr'], 16); rows.append((a if a < 0x4000 else b * 0x4000 + a - 0x4000, r))
    rows.sort(key=lambda x: x[0])
    for i, (o, r) in enumerate(rows):
        if 'no organic run reached it' not in r['note']: continue
        n += 1; e = min(rows[i + 1][0] if i + 1 < len(rows) else len(seen), (o // 0x4000 + 1) * 0x4000); k = int(seen[o:e].sum())
        if k: bad += 1; print('%s %s:%s %s: %d of %d bytes reached by the keys' % (t, r['bank'], r['addr'], r['name'], k, e - o))
print('%d notes say that no organic run reached the block, %d of them wrong' % (n, bad))
sys.exit(1 if bad else 0)
