#!/usr/bin/env python3
"""Where the never-reached assets of the Japanese ROM are in the international and Gold ROMs, and how much of them the runs of those ROMs read.

  tools/never_reached_port.py us|gold --jp JP.gb --rom OTHER.gb [--check]

Writes roms/<folder>/assets/never_reached_<tag>.csv: one row per span of roms/jp_rev_a/experiments/unidentified/really_unused.csv whose tier is not
`shown`, with the current Japanese label at its address. <tag>_status:
  same address     the same bytes at the same address
  own version      the build keeps the block at this place (its label, disasm/layers/sym_names_<tag>_port.csv) with other bytes
  moved            the same bytes elsewhere (the ported place first, else the first match of 64 bytes or more)
  small match elsewhere (coincidence possible)   the same, under 64 bytes
  absent           no such bytes
Bytes read: trace/cov_<tag>_recipe.npz, by the keys alone (`dr`, organic) or also in forced runs (`fdr`). Read is not shown: what reaches the screen is
in display_check_us.csv (tools/intl_display_check.py). --check compares the table with a fresh one (the consistency checker runs it).
"""
import argparse, csv, io, os, re, sys, collections
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); sys.path.insert(0, HERE)
import port_addr
ap = argparse.ArgumentParser(); ap.add_argument('tag', choices=('us', 'gold')); ap.add_argument('--jp', required=True); ap.add_argument('--rom', required=True); ap.add_argument('--check', action='store_true')
a = ap.parse_args(); T = a.tag; A = port_addr.Addr(T)
J, G = open(a.jp, 'rb').read(), open(a.rom, 'rb').read()
def off(b, ad): return ad if ad < 0x4000 else b * 0x4000 + ad - 0x4000
def loc(o): return '%02X:%04X' % (o >> 14, o if o < 0x4000 else o % 0x4000 + 0x4000)
z = np.load(os.path.join(A.dir, 'trace', 'cov_%s_recipe.npz' % T)); org = z['dr'] > 0; anyr = org | (z['fdr'] > 0)
out = []
for r in csv.DictReader(open(os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'unidentified', 'really_unused.csv'), encoding='utf-8')):
    if r['tier'] == 'shown': continue
    b, ad, n = int(r['bank'], 16), int(r['addr'], 16), int(r['bytes']); o = off(b, ad); blk = J[o:o + n]
    p = A.addr(b, ad) if (b, ad) in A.jp else None; p = None if p is None else off(b, p)
    if G[o:o + n] == blk: f, st = o, 'same address'
    elif p is not None and G[p:p + n] != blk and ((b, ad) in A.named or (b, ad) in A.placed): f, st = p, 'own version'
    else:
        f = p if p is not None and G[p:p + n] == blk else G.find(blk)
        st = 'absent' if f < 0 else 'moved' if n >= 64 or f == p else 'small match elsewhere (coincidence possible)'
    rd = lambda m: int(m[f:f + n].sum()) if f >= 0 else 0
    out.append({'jp_bank': r['bank'], 'jp_addr': r['addr'], 'bytes': n, 'jp_name': A.jp.get((b, ad), r['name']), 'jp_tier': r['tier'], T + '_addr': loc(f) if f >= 0 else '',
                T + '_status': st, T + '_bytes_read_any_run': rd(anyr), T + '_bytes_read_organic': rd(org)})
s = io.StringIO(); w = csv.DictWriter(s, list(out[0]), lineterminator='\n'); w.writeheader(); w.writerows(out)
path = os.path.join(A.dir, 'assets', 'never_reached_%s.csv' % T)
c = collections.Counter(r[T + '_status'] for r in out); here = [r for r in out if r[T + '_status'] in ('same address', 'moved')]
print('%s: %d blocks, %s; in this ROM with the same bytes: %d (%d bytes), %d with no byte read by the keys' % (T, len(out), dict(c), len(here), sum(r['bytes'] for r in here), sum(not r[T + '_bytes_read_organic'] for r in here)))
if a.check:
    if open(path, encoding='utf-8', newline='').read() != s.getvalue(): print('stale: %s (rerun tools/never_reached_port.py %s)' % (os.path.relpath(path, REPO), T)); sys.exit(1)
else: open(path, 'w', encoding='utf-8', newline='').write(s.getvalue())
