#!/usr/bin/env python3
"""BGB runs of the animation border (settings $1060, echo $1139) out of range, on the animation player and the animation editor.

  run_anim_border.py BASE.sav OUTDIR --values 0x00,0x13,... [--screens play,edit] [--frames 4] [--rom jp] [--workers 2]

The animation list ($1000-$102E) is set to photos 0..frames-1 (rest $FE) so the player has something to play; both settings copies
re-signed (glitch_save.set_settings_byte). Screens (tools/jp/guide_nodes.py): play = VIEW, SHOW, ANIMATION, A (V A R A D A A, 13:07);
edit = STUDIO EDIT ANIMATION editor (D s D A D A A, 12:01). End state, PC and the SRAM read back as in run_vector.py.
"""
import argparse, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import glitch_save as GS
import run_vector as RV
from run_border import ROMS, seq_for, _init
PATHS = dict(play='V A R A D A A', edit='D s D A D A A', pick='D s D A D A A s')

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--values', required=True)
    ap.add_argument('--screens', default='play,edit'); ap.add_argument('--frames', type=int, default=4); ap.add_argument('--rom', default='jp')
    ap.add_argument('--workers', type=int, default=2); ap.add_argument('--wait', type=int, default=300)
    a = ap.parse_args(); out = os.path.abspath(a.out); os.makedirs(out, exist_ok=True)
    rom, vk = ROMS[a.rom]; base = open(a.base, 'rb').read()
    rf = os.path.join(out, 'results.json'); res = json.load(open(rf)) if os.path.exists(rf) else {}
    jobs = []
    for v in [int(x, 0) for x in a.values.split(',')]:
        b = bytearray(base)
        for i in range(47): GS.set_settings_byte(b, 0x1000 + i, i if i < a.frames else 0xFE)
        GS.set_settings_byte(b, 0x1060, v)
        sav = os.path.join(out, 'anim_%02X.sav' % v); open(sav, 'wb').write(bytes(b))
        for s in a.screens.split(','):
            name = '%s_%s_%02X' % (a.rom, s, v); res.setdefault(name, {})
            jobs.append((name, rom, sav, seq_for(PATHS[s], vk, a.wait), out))
    dirs = ['/home/claude/bgbx'] + ['/home/claude/bgbx_w%d' % i for i in range(1, a.workers)]
    import multiprocessing as mp
    q = mp.Manager().Queue()
    for d in dirs: q.put(d)
    with mp.Pool(len(dirs), initializer=_init, initargs=(q,)) as p:
        for name, st in p.imap_unordered(RV.job, jobs, chunksize=1):
            res[name].update(st); print('%-20s %s:%s %s' % (name, st['mode'], st['state'], st['pc']), flush=True)
            json.dump(res, open(rf, 'w'), indent=1, sort_keys=True)
