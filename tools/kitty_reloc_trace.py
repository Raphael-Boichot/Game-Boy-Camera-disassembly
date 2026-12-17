#!/usr/bin/env python3
"""Hello Kitty: find the addresses that do not move with their bank (2026-12-17; the check itself is tools/kitty_relocation_check.py).

  tools/kitty_reloc_trace.py BANK PATH [PATH ...]

The tree is built twice, as it is and with bank BANK's content moved by 16 bytes (256 for a bank with page-aligned tables), and each
path of trace/paths_kitty.csv is replayed in the core on both builds, frame by frame, keeping for every frame the ROM bytes read or executed
and the instruction that did it. A byte of bank BANK at A in the first build is at A + 16 in the second; the
first frame where the two builds' sets of bytes differ (once that shift is taken out) is printed with the bytes and their
readers: a read of the moved build at an address that did not move is an address the source still holds as a number."""
import csv, hashlib, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
sys.path.insert(0, HERE)

if sys.argv[1] == '--play':                      # one build, one path, in its own process (the core keeps state between ROMs)
    import numpy as np
    sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
    rom, path, out = sys.argv[2:5]
    BIT = dict(A=1, B=2, Select=4, Start=8, Right=0x10, Left=0x20, Up=0x40, Down=0x80)
    def cm(b): return ((b << 4) | (b >> 4)) & 0xFF
    def tap(k):
        if k == '-': return [0] * 98
        ks, n = (k.split('*') + [None])[:2]; b = cm(sum(BIT[x] for x in ks.split('+')))
        return [b] * int(n) if n else [b] * 8 + [0] * 90
    G.load_rom(rom); G.reset(bytes(0x20000)); G.run(600); base = bytearray(bytes(G.sram()))
    KITTS = bytes(base[:0x100A]) + b'\x99\x99\x99' + bytes(base[0x100D:])
    r = next(r for r in csv.DictReader(open(os.path.join(KD, 'trace', 'paths_kitty.csv'))) if r['path'] == path)
    keys = [x for t in r['keys'].split(':', 1)[-1].split() for x in tap(t)]
    G.load_rom(rom); G.reset(KITTS)
    seq = [None] * 700
    if r['keys'].startswith('photo:'): seq += [x for t in 'A A A B'.split() for x in tap(t)]
    seq += keys + [0] * 120
    bank_, sh_, lo_, hi_, dump = (int(x) for x in sys.argv[5:10])      # the moved bank's offsets are taken back to the first build's
    ex, dr, rd = G.cov_exec(), G.cov_dread(), G.cov_reader()
    hs = []
    for f, k in enumerate(seq):
        if k is not None: G.keys(k)
        ex[:] = 0; dr[:] = 0; rd[:] = 0
        G.run(1)
        i = np.flatnonzero((ex != 0) | (dr != 0)); t = i.copy()
        if sh_:
            m = (i >= lo_ + sh_) & (i < hi_ + sh_); t[m] -= sh_; t[(i >= lo_) & (i < lo_ + sh_)] = -1
        hs.append(int.from_bytes(hashlib.md5(np.sort(t).tobytes()).digest()[:8], "little", signed=True))
        if f == dump: np.savez(out + '.frame.npz', t=t, o=i, r=rd[i]); break
    np.save(out, np.array(hs, dtype=np.int64))
    sys.exit(0)

import numpy as np
import make_source
make_source.T = make_source.TREES['hello_kitty']; make_source.MD5 = make_source.T['md5']
bank = int(sys.argv[1], 16); paths = [x for x in sys.argv[2:] if not x.startswith('--')]
limit = int(os.environ.get("LIMIT", "12"))
S = {}
for l in open(os.path.join(KD, 'pocketcamera_kitty.sym')):
    m = re.match(r'([0-9a-f]{2}):([0-9a-f]{4}) (\w+)$', l)
    if m: S[(int(m.group(1), 16), int(m.group(2), 16))] = m.group(3)
def name(b, a):
    k = max(((bb, aa) for (bb, aa) in S if bb == b and aa <= a), default=None)
    return '%02X:%04X' % (b, a) + (' %s+$%X' % (S[k], a - k[1]) if k else '')
def move(w, b):
    p = os.path.join(w, 'bank_%03x.asm' % b)
    L = open(p, encoding='utf-8').read().rstrip('\n').split('\n')
    sec = next(k for k, l in enumerate(L) if l.startswith('SECTION')); last = max(k for k, l in enumerate(L) if l.strip())
    m = re.match(r'^(\s+ds )\$([0-9a-f]+)(, \$[0-9a-f]{2}.*)$', L[last])
    sh = 256 if any(l.lstrip().startswith('ASSERT LOW(') for l in L) else 16
    pad = int(m.group(2), 16); assert pad >= sh, 'no room'
    L[last] = '%s$%x%s' % (m.group(1), pad - sh, m.group(3)); L.insert(sec + 1, '    ds %d, $00 ; relocation check' % sh)
    open(p, 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n'); return sh, 0x8000 - pad
tmp = tempfile.mkdtemp(prefix='kitty_rtrace_'); src = os.path.join(KD, 'src')
b0 = os.path.join(tmp, 'base.gb'); make_source.build(src, b0)
w = os.path.join(tmp, 'w'); shutil.copytree(src, w); sh, end = move(w, bank)
b1 = os.path.join(tmp, 'moved.gb'); make_source.build(w, b1)
lo, hi = bank * 0x4000, bank * 0x4000 + (end - 0x4000)          # the moved content, as ROM offsets of the first build
def back(o):                                                      # an offset of the moved build -> the first build's
    return o - sh if lo + sh <= o < hi + sh else (None if lo <= o < lo + sh else o)
def rdr(v):
    b, pc = (v >> 16) & 0xFF, v & 0xFFFF
    if b == bank and 0x4000 + sh <= pc < end + sh: pc -= sh
    return name(b if pc >= 0x4000 else 0, pc)
def play(rom, p, tr, dump=-1):
    o = os.path.join(tmp, 'p.npy')
    subprocess.run([sys.executable, __file__, '--play', rom, p, o] + [str(x) for x in ((bank, sh, lo, hi) if tr else (0, 0, 0, 0))] + [str(dump)], check=True)
    return np.load(o) if dump < 0 else dict(np.load(o + '.frame.npz'))
for p in paths:
    ha, hb = play(b0, p, False), play(b1, p, True)
    f0 = next((f for f in range(min(len(ha), len(hb))) if ha[f] != hb[f]), None)
    if f0 is None: print(p, ': same'); continue
    print(p, ': first difference at frame', f0)
    FA, FB = play(b0, p, False, f0), play(b1, p, True, f0)
    A = dict(zip(FA['t'].tolist(), FA['r'].tolist())); B = {t: (o, r) for t, o, r in zip(FB['t'].tolist(), FB['o'].tolist(), FB['r'].tolist())}
    na = sorted(set(A) - set(B)); nb = sorted(set(B) - set(A))
    def nm(x): return name(x >> 14, (x & 0x3FFF) + (0x4000 if x >= 0x4000 else 0))
    def data(x, r): return not (((r >> 16) & 0xFF, r & 0xFFFF) == ((x >> 14), (x & 0x3FFF) + (0x4000 if x >= 0x4000 else 0)) or (x < 0x4000 and r & 0xFFFF == x))
    na = [x for x in na if data(x, A[x])] + [x for x in na if not data(x, A[x])]; nb = [t for t in nb if data(B[t][0], B[t][1])] + [t for t in nb if not data(B[t][0], B[t][1])]   # data reads first
    for x in na[:limit]: print('   only in the first build : %s read by %s' % (nm(x), rdr(A[x])))
    for t in nb[:limit]:
        o, r = B[t]; bb, aa = o >> 14, (o & 0x3FFF) + (0x4000 if o >= 0x4000 else 0)
        print('   only in the moved build: %02X:%04X (first build %s) read by %s' % (bb, aa, nm(t) if t >= 0 else 'inserted bytes', rdr(r)))
shutil.rmtree(tmp, ignore_errors=True)
