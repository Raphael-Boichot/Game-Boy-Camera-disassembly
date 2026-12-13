#!/usr/bin/env python3
"""BGB runs of a hot spot whose JUMP byte (tag F4F) points at a ghost, a junk vector entry, WRAM past the vector or a raw photo number.

  run_hotspot.py BASE.sav OUTDIR --cases CASES.json [--after 50,300] [--rom jp] [--workers 2]

CASES.json: {"name": {"jump": J, "effect": 0, "sound": $FF, "vector": "30 hex bytes" (optional), "slot": 1}, ...}. Hot spot 0 of the slot (default slot 1
= photo 1 with the identity vector) at (8, 7), the hot-spot viewer of photo 1 (V A R A D D A A -> 0C:03, the pointer starts on (8, 7)),
then A, and a screenshot N frames after the press for every N of --after. End mode:state, PC and the SRAM read back as in run_vector.py.
"""
import argparse, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import glitch_save as GS
import run_vector as RV
from run_border import ROMS, seq_for, _init

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--cases', required=True)
    ap.add_argument('--after', default='50,300'); ap.add_argument('--again', type=int, default=0, help='extra A presses (300 frames apart) after the jump'); ap.add_argument('--rom', default='jp'); ap.add_argument('--workers', type=int, default=2)
    a = ap.parse_args(); out = os.path.abspath(a.out); os.makedirs(out, exist_ok=True)
    rom, vk = ROMS[a.rom]; base = open(a.base, 'rb').read(); cases = json.load(open(a.cases))
    rf = os.path.join(out, 'results.json'); res = json.load(open(rf)) if os.path.exists(rf) else {}
    jobs = []
    for cname, c in cases.items():
        b = bytearray(base)
        if 'vector' in c: GS.set_vector(b, bytes.fromhex(c['vector'].replace(' ', '')))
        GS.set_hotspot(b, c.get('slot', 1), effect=c.get('effect', 0), jump=c['jump'], sound=c.get('sound', 0xFF))
        sav = os.path.join(out, 'hs_%s.sav' % cname); open(sav, 'wb').write(bytes(b))
        vec = list(b[0x11B2:0x11D0]); rn, cnt = RV.renumber(vec)
        j = c['jump']; tgt = (rn[j] if j < 30 else 'WRAM $%04X' % (0xD563 + j)) if j < 0x80 else j
        for n in a.after.split(','):
            name = '%s_%s_f%s' % (a.rom, cname, n)
            res.setdefault(name, {}).update(jump='%02X' % j, target=tgt if isinstance(tgt, str) else '%02X' % tgt)
            seq = seq_for('V A R A D D A A', vk, 250) + [('A', 4, 300)] * a.again + [('A', 4, int(n))]
            jobs.append((name, rom, sav, seq, out))
    dirs = ['/home/claude/bgbx'] + ['/home/claude/bgbx_w%d' % i for i in range(1, a.workers)]
    import multiprocessing as mp
    q = mp.Manager().Queue()
    for d in dirs: q.put(d)
    with mp.Pool(len(dirs), initializer=_init, initargs=(q,)) as p:
        for name, st in p.imap_unordered(RV.job, jobs, chunksize=1):
            res[name].update(st); print('%-30s %s:%s %s' % (name, st['mode'], st['state'], st['pc']), flush=True)
            json.dump(res, open(rf, 'w'), indent=1, sort_keys=True)
