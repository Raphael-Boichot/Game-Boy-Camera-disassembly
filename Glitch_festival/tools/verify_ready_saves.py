#!/usr/bin/env python3
"""Replays every save of make_glitch_saves.py in BGB with the key path given in HOW_TO_TRIGGER.md and records the end state + screenshot.

  verify_ready_saves.py READYDIR OUTDIR [--rom jp]
The resurrection save is run twice: delete photo 1, then a new boot on the SRAM left by that run (the album grid).
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import run_vector as RV
from run_border import ROMS, seq_for, _init
FRAME, GRID, SHUT, HOT = 'V A A A A R A', 'V A A', 'A A A', 'V A R A D D A A'
PLAN = {'01_': [('frame', FRAME, [])], '02_vector_ghost_fill': [('grid', GRID, []), ('shutter', SHUT, [])],
        '02_vector_all_slot1': [('grid', GRID, []), ('open', 'V A A A', [])],
        '02_vector_resurrect': [('delete', 'V A A A A D A A B B B B', [])],
        '03_': [('hotspot', HOT, [('A', 4, 300)])], '05_': [('play', 'V A R A D A A', []), ('edit', 'D s D A D A A', [])]}
if __name__ == '__main__':
    ready, out = sys.argv[1], os.path.abspath(sys.argv[2]); rom, vk = ROMS[sys.argv[4] if len(sys.argv) > 4 else 'jp']
    os.makedirs(out, exist_ok=True); jobs = []
    for f in sorted(os.listdir(ready)):
        if not f.endswith('.sav'): continue
        plan = next(v for k, v in PLAN.items() if f.startswith(k))
        for tag, path, extra in plan:
            jobs.append(('%s__%s' % (f[:-4], tag), rom, os.path.join(ready, f), seq_for(path, vk, 300) + extra, out))
    import multiprocessing as mp
    dirs = ['/home/claude/bgbx', '/home/claude/bgbx_w1']; q = mp.Manager().Queue()
    for d in dirs: q.put(d)
    res = {}
    with mp.Pool(2, initializer=_init, initargs=(q,)) as p:
        for name, st in p.imap_unordered(RV.job, jobs, chunksize=1): res[name] = st
    name = '02_vector_resurrect__delete'                       # second boot on what the delete left in SRAM
    after = os.path.join(out, name + '_after.sav')
    if os.path.exists(after):
        os.environ['BGB_DIR'] = dirs[0]
        n2, st = RV.job(('02_vector_resurrect__reboot_grid', rom, after, seq_for(GRID, vk, 300), out)); res[n2] = st
    for k, v in sorted(res.items()): print('%-46s %02X:%02X PC=%s' % (k, v['mode'], v['state'], v['pc']))
    json.dump(res, open(os.path.join(out, 'results.json'), 'w'), indent=1, sort_keys=True)
