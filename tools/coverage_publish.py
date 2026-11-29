#!/usr/bin/env python3
"""Publish the item 14 coverage of one ROM into its folder (ROADMAP item 14, 2026-11-29; owner: the new runs and the old ones, "new ∪ old").

  tools/coverage_publish.py TAG MERGED.npz

MERGED = WORK/TAG/merged/cov.npz of coverage/tools/rerun_rom.py (the one recipe with the sensor model, its extras included).
Writes roms/<folder>/trace/cov_<tag>_recipe.npz: the new layer, the same recipe for every ROM. Its ex / dr / rdr are the organic part only
(joypad, SRAM image and light: the entries of the fuzzer without a state poke, the replays, the link and sensor scenarios, the ROM's own
key-path tools); the forced part (the fuzzer's state pokes, the forced sweeps) is kept apart as fex / fdr (every run) and is used by no
pipeline: a poked state also runs and reads what no game state reaches (the Japanese forced part entered two dead routines, docs §13.9),
and a read in such a run would turn a leftover into "read in the runs".
For the Japanese, international, Gold and prototype ROMs the runs file trace/cov_<tag>_runs.npz becomes the union of the old runs and the new
layer; the old runs are kept as trace/cov_<tag>_runs_v1.npz (made from cov_<tag>_runs.npz the first time, never rewritten), so a rerun of this
tool gives the same union. Hello Kitty's tools read every trace/cov_kitty_*.npz (the old files stay as they are): only the recipe is written.
"""
import os, shutil, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
F = dict(jp='jp_rev_a', us='us_eu', gold='gold', kitty='hello_kitty', proto='prototype_debagame')
tag, merged = sys.argv[1], sys.argv[2]; T = os.path.join(REPO, 'roms', F[tag], 'trace')
z = np.load(merged); n = len(z['ex'])
oex = z['oex'] if 'oex' in z.files else z['ex']; odr = (z['odr'] != 0) if 'odr' in z.files else (z['dr'] != 0)    # ex values: 1 = opcode byte, 2 = operand (the core)
rdr = z['rdr'].astype(np.uint32) if 'rdr' in z.files else np.zeros(n, np.uint32)
rec = dict(ex=oex.astype(np.uint8), dr=odr.astype(np.uint8), rdr=np.where(odr, rdr, 0).astype(np.uint32),
           fex=z['ex'].astype(np.uint8), fdr=(z['dr'] != 0).astype(np.uint8))
np.savez_compressed(os.path.join(T, 'cov_%s_recipe.npz' % tag), **rec)
msg = 'recipe: executed %d bytes joypad and SRAM only (%d with the forced part)' % ((rec['ex'] != 0).sum(), (rec['fex'] != 0).sum())
if tag != 'kitty':
    runs, v1 = os.path.join(T, 'cov_%s_runs.npz' % tag), os.path.join(T, 'cov_%s_runs_v1.npz' % tag)
    if not os.path.exists(v1): shutil.copy(runs, v1)
    o = dict(np.load(v1)); out = dict(o)
    def mex(a, b): return np.where((a == 1) | (b == 1), 1, np.where((a != 0) | (b != 0), 2, 0)).astype(np.uint8)
    out['ex'] = mex(o['ex'], rec['ex']); out['dr'] = ((o['dr'] != 0) | (rec['dr'] != 0)).astype(np.uint8)
    if 'rdr' in o: out['rdr'] = np.where(o['rdr'] != 0, o['rdr'], rec['rdr']).astype(np.uint32)
    if 'oex' in o: out['oex'] = mex(o['oex'], rec['ex'])
    if 'odr' in o: out['odr'] = ((o['odr'] != 0) | (rec['dr'] != 0)).astype(np.uint8)
    np.savez_compressed(runs, **out)
    msg += '; runs = old (%d) + new: %d bytes' % ((o['ex'] != 0).sum(), (out['ex'] != 0).sum())
print('coverage_publish %s: %s' % (tag, msg))
