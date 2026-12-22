#!/usr/bin/env python3
"""The Gold edition's own blocks that no run read (docs/unused_and_trivia.md, Gold section), from the Gold ROM's own coverage runs in the core (coverage/tools/coverage_run.py with
GBCAM_ROM = the Gold ROM: a fresh run, a run on the unlocking saves and a third one, about one hour each).

  tools/never_reached_gold.py INTL.gb GOLD.gb OUTDIR COV.npz [COV.npz ...]

One table (OUTDIR); the Japanese leftovers kept in this ROM are the work of tools/never_reached_port.py:
  gold_own_never_read.csv   the data blocks of the Gold ROM whose bytes differ from the international ROM at the same address (the Gold edition's own content) and
                                 that no organic Gold run read; plus the counts of those that were read
A byte read by a forced run only (state pokes) does not count as organic."""
import sys, os, csv, collections
import numpy as np
U, G = (open(p, 'rb').read() for p in sys.argv[1:3]); OUT = sys.argv[3]; COVS = sys.argv[4:]
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.makedirs(OUT, exist_ok=True)
def off(b, a): return a if b == 0 else b * 0x4000 + a - 0x4000
def loc(o): return '%02X:%04X' % (o // 0x4000, o if o < 0x4000 else o % 0x4000 + 0x4000)
dr = np.zeros(len(G), bool); odr = np.zeros(len(G), bool)
for c in COVS:
    z = np.load(c); o = z['odr' if 'odr' in z.files else 'dr'][:len(G)] > 0; odr |= o          # cov_gold_recipe.npz: dr = by the keys, fdr = forced
    dr |= o | (z['fdr'][:len(G)] > 0 if 'fdr' in z.files else z['dr'][:len(G)] > 0)
# ---- B: the Gold edition's own data blocks (bytes differ from the international ROM), read or not
names = {}
for suf in ('', '_loaders', '_reads', '_checked', '_hand'):
    p = os.path.join(ROOT, 'roms', 'gold', 'disasm', 'layers', 'sym_names_gold%s.csv' % (suf or '_port'))
    if not os.path.exists(p): continue
    for r in csv.DictReader(open(p, encoding='utf-8')):
        k = off(int(r['bank'], 16), int(r['addr'], 16))
        if r['name'] == '-': names.pop(k, None)
        else: names[k] = r['name']
starts = sorted(names); code = set()
import json
for k, n in json.load(open(os.path.join(ROOT, 'roms', 'gold', 'trace', 'trace_gold.json')))['code'].items():
    if n > 0: b, a = k.split(':'); o = off(int(b, 16), int(a, 16)); code.update(range(o, o + n))
KINDS = ('Gfx_', 'Map_', 'Sheet_', 'StampCat', 'AlbumB', 'Font_', 'Src_', 'Data_', 'Unused_', 'BgMap_', 'WildFrame', 'Border', 'Song', 'Sfx')
outB = []; cnt = collections.Counter()
for i, o in enumerate(starts):
    nm = names[o]
    if not nm.startswith(KINDS) or o in code: continue
    e = min(starts[i + 1] if i + 1 < len(starts) else len(G), (o // 0x4000 + 1) * 0x4000); n = e - o
    diff = sum(1 for x in range(o, e) if G[x] != U[x])
    if not diff: continue
    ro = int(odr[o:e].sum()); rd = int(dr[o:e].sum())
    cnt['own, read organically' if ro else ('own, read only by forced runs' if rd else 'own, never read')] += 1
    if ro == 0: outB.append(dict(gold_addr=loc(o), bytes=n, name=nm, bytes_differing_from_intl=diff, read_any_run=rd, read_organic=ro))
with open(os.path.join(OUT, 'gold_own_never_read.csv'), 'w', newline='', encoding='utf-8') as fh:
    w = csv.DictWriter(fh, fieldnames=['gold_addr', 'bytes', 'name', 'bytes_differing_from_intl', 'read_any_run', 'read_organic'], lineterminator='\n'); w.writeheader(); w.writerows(outB)
print('B:', dict(cnt))
