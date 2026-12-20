#!/usr/bin/env python3
"""Prototype (DEBAGAME): the recorded key paths that tools/proto_relocation_check.py replays (roms/prototype_debagame/trace/paths_proto.csv).

  tools/proto_paths.py PROTO.gb [--corpus blank:DIR/corpus.jsonl owner:DIR/corpus.jsonl ...] [--save OWNER.sav] [--out CSV]

Every path is the exact joypad byte of every frame from a cold boot, in the core's mask (directions in the low nibble, buttons high, as
tools/proto_coverage.py records them), written as run-length tokens `kk*n` (n frames of key byte kk), and the save it starts from: `blank`
(128 KiB of $00) or `owner` (the owner's prototype save, PROTOTYPE_SAVE_DATA.sav of the session attachments; never committed). Kinds:
  menu    the 13 menu paths of trace/menu_paths_proto.csv (tools/proto_bgb_scenarios.py), with that script's timings: 400 free frames after
          the boot, a key held 4 frames (the `A(30 frames)` of MOVIE TEST 30), then 90 frames after the first A, 20 after Up / Down, 120 after
          any other key;
  first   the first key history that reached each GAME_SEQ value in the committed coverage runs (trace/runs/run_blank|run_save/modes.csv);
  corpus  entries of new tools/proto_coverage.py runs (--corpus SAVE:FILE), chosen greedily: each adds the most ROM bytes executed or read
          (cov_exec | cov_dread, replayed in the core) to what the paths before it cover, until an entry adds fewer than 16 bytes.
Prints, per kind, the paths and the ROM bytes they execute or read, and the union."""
import argparse, csv, json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); sys.path.insert(0, os.path.join(REPO, 'coverage', 'src'))
import numpy as np, gbcov as G
PD = os.path.join(REPO, 'roms', 'prototype_debagame', 'trace')
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--corpus', nargs='*', default=[]); ap.add_argument('--save', default='')
ap.add_argument('--out', default=os.path.join(PD, 'paths_proto.csv')); a = ap.parse_args()
BIT = dict(A=1, B=2, Select=4, Start=8, Right=0x10, Left=0x20, Up=0x40, Down=0x80)
def cm(b): return ((b << 4) | (b >> 4)) & 0xFF                 # BGB / key names -> the core's mask
def rle(fr):
    out = []
    for k in fr:
        if out and out[-1][0] == k: out[-1][1] += 1
        else: out.append([k, 1])
    return ' '.join('%02x*%d' % (k, n) for k, n in out)
def menu_frames(spec):
    fr = [0] * 650                                              # 250-frame boot hold + 400 free frames (BGB); the core needs 3 fewer, harmless here
    if spec == '(none)': return fr
    for i, (k, held) in enumerate(re.findall(r'(\w+)(?:\((\d+) frames\))?', spec)):
        hold = int(held) if held else 4
        fr += [cm(BIT[k])] * hold + [0] * (90 if i == 0 else 20 if k in ('Up', 'Down') else 120)
    return fr
SAVES = {'blank': bytes(0x20000)}
if a.save: SAVES['owner'] = open(a.save, 'rb').read()
G.load_rom(a.rom)
def cover(save, fr):
    G.reset(SAVES[save]); G.cov_exec()[:] = 0; G.cov_dread()[:] = 0
    for k in fr: G.keys(k); G.run(1)
    G.keys(0); G.run(120)
    return (G.cov_exec() > 0) | (G.cov_dread() > 0)
rows = []
for r in csv.DictReader(open(os.path.join(PD, 'menu_paths_proto.csv'))):
    rows.append(('menu_' + r['path'].replace(' > ', '_').replace(' ', '_'), 'menu', 'blank', menu_frames(r['keys_after_boot'])))
for run, save in (('run_blank', 'blank'), ('run_save', 'owner')):
    if save not in SAVES: print('proto_paths: no --save, the paths of %s are left out' % run); continue
    for r in csv.DictReader(open(os.path.join(PD, 'runs', run, 'modes.csv'))):
        rows.append(('%s_seq%s' % (run, r['game_seq']), 'first', save, list(bytes.fromhex(r['keys']))))
union = None; per = {}
for name, kind, save, fr in rows:
    c = cover(save, fr); union = c if union is None else union | c; per[kind] = per.get(kind, 0) + 1
for spec in a.corpus:
    save, f = spec.split(':', 1)
    if save not in SAVES: sys.exit('proto_paths: --corpus %s needs --save' % spec)
    E = [json.loads(l) for l in open(f)]; covs = [cover(save, list(bytes.fromhex(e['keys']))) for e in E]; tag = os.path.basename(os.path.dirname(f))
    while True:
        gain = [int((c & ~union).sum()) for c in covs]; i = int(np.argmax(gain))
        if gain[i] < 16: break
        union |= covs[i]; rows.append(('corpus_%s_%d' % (tag, E[i]['i']), 'corpus', save, list(bytes.fromhex(E[i]['keys']))))
        per['corpus'] = per.get('corpus', 0) + 1
with open(a.out, 'w', newline='') as fo:
    w = csv.writer(fo, lineterminator='\n'); w.writerow(['path', 'kind', 'save', 'frames', 'keys'])
    for name, kind, save, fr in rows: w.writerow([name, kind, save, len(fr), rle(fr)])
print('proto_paths: %d paths (%s), %d ROM bytes executed or read -> %s' % (len(rows), ', '.join('%s %d' % kv for kv in per.items()), int(union.sum()), os.path.relpath(a.out, REPO)))
