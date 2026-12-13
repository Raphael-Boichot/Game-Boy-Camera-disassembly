#!/usr/bin/env python3
"""BGB runs of the border-number glitch: one save per value of the photo tag byte F54, one screen per run.

  run_border.py BASE.sav OUTDIR --values 0x00,0x12,0x13,... --screens frame,slide,delete [--rom jp|us] [--workers 2]

Screens (key paths of tools/jp/guide_nodes.py, 'V' = VIEW key, Left on the Japanese ROM, Right on the international one):
  frame   V A A A A R A   album, photo, photo menu, FRAME icon, A = the border picker (Mode09 State08 loads F54, 02:4E31)
  slide   V A R A A A     SHOW menu, SLIDE SHOW, ROLL IT (mode 0A: Photo_LoadBorder_Far then Border_LoadMap_LcdOff)
  delete  V A A A A D A   photo menu, DELETE icon, A = confirmation screen (Mode0F ConfirmInit draws the photo in its border)
Writes OUTDIR/<rom>_<screen>_<value>.bmp and results.json: (mode, state, PC) at the end of each run. A PC outside the ROM
($8000+) or a mode that is not the screen's mode is the first sign of a crash; the picture decides.
"""
import argparse, json, os, sys
from concurrent.futures import ProcessPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(REPO, 'tools', 'jp'))
import glitch_save as GS

ROMS = dict(jp=('/root/work/roms/pocketcamera_jp.gb', 'L'), us=('/root/work/roms/gbcam_us.gb', 'R'), gold=('/root/work/roms/gbcam_gold.gb', 'R'))
PATHS = dict(frame='V A A A A R A', slide='V A R A A A', delete='V A A A A D A')
NAME = dict(A='A', B='B', L='Left', R='Right', U='Up', D='Down', s='Select', S='Start')


def seq_for(path, vk, tail_wait):
    toks = [vk if t == 'V' else t for t in path.split()]
    seq = [('A', 4, 200)] + [(NAME[t], 4, 60 if t in 'LRUD' else 200) for t in toks]
    k, h, w = seq[-1]; seq[-1] = (k, h, tail_wait)
    return seq


def _init(q):
    os.environ['BGB_DIR'] = q.get()          # one BGB folder per worker (the ini and debugmsg.txt are per folder)


def job(arg):
    name, rom, sav, seq, outdir = arg
    import bgb_run
    r = bgb_run.run(rom, sav, os.path.join(outdir, name), seq, timeout=600)
    return name, dict(mode=r['mode'], state=r['state'], pc=r['pc'] and '%04X' % r['pc'], rc=r['rc'])


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--values', required=True)
    ap.add_argument('--screens', default='frame'); ap.add_argument('--rom', default='jp'); ap.add_argument('--workers', type=int, default=2)
    ap.add_argument('--wait', type=int, default=300, help='frames after the last key')
    a = ap.parse_args()
    out = os.path.abspath(a.out); os.makedirs(out, exist_ok=True)
    rom, vk = ROMS[a.rom]
    base = bytearray(open(a.base, 'rb').read())
    jobs = []
    for v in [int(x, 0) for x in a.values.split(',')]:
        b = bytearray(base)
        for n in range(1, 31): GS.set_tag_byte(b, n, 0x54, v)
        sav = os.path.join(out, 'border_%02X.sav' % v); open(sav, 'wb').write(bytes(b))
        for s in a.screens.split(','):
            jobs.append(('%s_%s_%02X' % (a.rom, s, v), rom, sav, seq_for(PATHS[s], vk, a.wait), out))
    dirs = ['/home/claude/bgbx'] + ['/home/claude/bgbx_w%d' % i for i in range(1, a.workers)]
    for d in dirs[1:]:
        if not os.path.exists(d): os.system('cp -r /home/claude/bgbx %s' % d)
    rf = os.path.join(out, 'results.json'); res = json.load(open(rf)) if os.path.exists(rf) else {}
    import multiprocessing as mp
    q = mp.Manager().Queue()
    for d in dirs: q.put(d)
    with mp.Pool(len(dirs), initializer=_init, initargs=(q,)) as p:
        for name, st in p.imap_unordered(job, jobs, chunksize=1):
            res[name] = st; print('%-24s %s' % (name, st), flush=True)
            json.dump(res, open(rf, 'w'), indent=1, sort_keys=True)
