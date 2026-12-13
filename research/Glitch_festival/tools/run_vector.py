#!/usr/bin/env python3
"""BGB runs with a hand-made photo state vector ($11B2, echo $11D7, both re-signed): what VIEW does with it.

  run_vector.py BASE.sav OUTDIR --cases CASES.json [--paths "V,V A,V A A" or "label=KEYS,..."] [--rom jp] [--workers 2] [--only name,name]

CASES.json: {"name": "30 hex bytes" | [30 ints], ...}. BASE should come from numbered_save.py (slot number stamped in each photo).
Key path tokens as in run_border.py ('V' = VIEW). One BMP per (case, path): OUTDIR/<rom>_<case>_<path>.bmp; results.json keeps the end
mode:state, PC, the vector and the count and renumbered vector that Photo_RenumberVector (02:4466) makes of it (computed here, C from code).
"""
import argparse, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(HERE, '..', '..', '..', 'tools', 'jp')); sys.path.insert(0, os.path.join(HERE, '..', '..', '..', 'tools'))
import glitch_save as GS
from run_border import ROMS, seq_for, _init


def renumber(v):                    # 02:4466 replayed: e = 0..29, the first entry equal to e becomes d++, then count = entries != $FF
    r = list(v); d = 0
    for e in range(30):
        for i in range(30):
            if r[i] == e:
                r[i] = d; d += 1; break
    return r, sum(1 for x in r if x != 0xFF)


def job(arg):
    name, rom, sav, seq, outdir = arg
    import bgb_run
    r = bgb_run.run(rom, sav, os.path.join(outdir, name), seq, timeout=600)
    res = dict(mode=r['mode'], state=r['state'], pc=r['pc'] and '%04X' % r['pc'], rc=r['rc'])
    if os.environ.get('BGB_WP'):      # watchpoint hits of this run (bgb_run writes them to $BGB_DIR/debugmsg.txt)
        import collections
        lf = os.path.join(bgb_run.BGB, 'debugmsg.txt')
        res['wp'] = dict(collections.Counter(l.strip() for l in open(lf, errors='replace') if l.strip())) if os.path.exists(lf) else {}
    w = r['st'].get('WRAM')
    if w: res.update(snd_req='%02X %02X %02X %02X %02X %02X' % (w[0x1D60], w[0x1D61], w[0x1D78], w[0x1D79], w[0x1D68], w[0x1D69]))   # wSndSfx1 req/running, wSndSfx4 req/running, wSndMusicReq, next byte
    after = r['st'].get('SRAM')
    if after:                        # SRAM at the end of the run (savestate): vector, block validity, which 4 KB slots changed
        import sram_analyze as S
        before = open(sav, 'rb').read()
        open(os.path.join(outdir, name + '_after.sav'), 'wb').write(after)
        st = S.status(bytearray(after))
        res.update(vector_after=after[0x11B2:0x11D0].hex(' '), vector_echo_after=after[0x11D7:0x11F5].hex(' '), vector_ok=st['vector'],
                   tags_bad=[i + 1 for i, t in enumerate(st['tags']) if t != (True, True)],
                   slots_changed=[n for n in range(1, 31) if before[0x2000 + (n - 1) * 0x1000:0x2000 + n * 0x1000] != after[0x2000 + (n - 1) * 0x1000:0x2000 + n * 0x1000]],
                   bank0_changed=before[:0x2000] != after[:0x2000])
    return name, res


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--cases', required=True)
    ap.add_argument('--paths', default='V,V A,V A A'); ap.add_argument('--rom', default='jp'); ap.add_argument('--workers', type=int, default=2)
    ap.add_argument('--wait', type=int, default=300); ap.add_argument('--only')
    a = ap.parse_args()
    out = os.path.abspath(a.out); os.makedirs(out, exist_ok=True)
    rom, vk = ROMS[a.rom]
    base = bytearray(open(a.base, 'rb').read())
    cases = json.load(open(a.cases))
    if a.only: cases = {k: v for k, v in cases.items() if k in a.only.split(',')}
    rf = os.path.join(out, 'results.json'); res = json.load(open(rf)) if os.path.exists(rf) else {}
    jobs = []
    for cname, v in cases.items():
        v = list(bytes.fromhex(v.replace(' ', ''))) if isinstance(v, str) else v
        b = bytearray(base); GS.set_vector(b, v)
        sav = os.path.join(out, 'vec_%s.sav' % cname); open(sav, 'wb').write(bytes(b))
        rn, cnt = renumber(v)
        for p in a.paths.split(','):
            tag = (p.split('=', 1)[0] if '=' in p else p.replace(' ', '')) or 'boot'; p = p.split('=', 1)[1] if '=' in p else p
            name = '%s_%s_%s' % (a.rom, cname, tag)
            res.setdefault(name, {}).update(vector=bytes(v).hex(' '), renumbered=bytes(rn).hex(' '), count=cnt)
            seq = seq_for(p, vk, a.wait) if p.strip() else [('A', 4, a.wait)]
            jobs.append((name, rom, sav, seq, out))
    dirs = ['/home/claude/bgbx'] + ['/home/claude/bgbx_w%d' % i for i in range(1, a.workers)]
    for d in dirs[1:]:
        if not os.path.exists(d): os.system('cp -r /home/claude/bgbx %s' % d)
    import multiprocessing as mp
    q = mp.Manager().Queue()
    for d in dirs: q.put(d)
    with mp.Pool(len(dirs), initializer=_init, initargs=(q,)) as p:
        for name, st in p.imap_unordered(job, jobs, chunksize=1):
            res[name].update(st); print('%-34s %s' % (name, st), flush=True)
            json.dump(res, open(rf, 'w'), indent=1, sort_keys=True)
