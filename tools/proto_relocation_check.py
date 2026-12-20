#!/usr/bin/env python3
"""Prototype (DEBAGAME): relocation check of roms/prototype_debagame/src/ in the core (the Hello Kitty tree has tools/kitty_relocation_check.py).

  tools/proto_relocation_check.py [--banks 00,04 | all | every] [--path NAME] [--save OWNER.sav] [--out CSV]

Every bank of this ROM holds its own number at $4000 and $7FFF (bank 0: $3FFF), which the ROM self-test BANK_TEST (00:06F5) reads at those
fixed addresses: they stay. For each bank asked (all of them at once with `all`; each of the 64 alone and then all at once with `every`), a copy of the tree gets 16 bytes inserted after the
bank's first number byte (bank 0: before the code at $0150; the vectors and the header stay) and taken from the last padding block of 16
bytes or more (bank 0: the 65 bytes after CHG_TIME_TBL_U, so the tables after it stay), so that everything in between moves; it is built
(tools/make_source.py build, the image as dumped, no rgbfix), then every path of trace/paths_proto.csv (tools/proto_paths.py; the paths that
start from the owner's save need --save, the others start from 128 KiB of $00) is replayed in the core on the original build and on the
moved one, with 120 free frames after the keys, and the end is compared: GAME_SEQ ($C0A0) and an md5 of VRAM, OAM, the LCD registers and
SRAM. A bank passes when every path ends the same. A bank with page-aligned tables (`ASSERT LOW(...) == 0`) moves by 256 bytes. A bank with no padding block that large is not moved. Needs rgbds on the PATH and the core
library (coverage/build.sh). --out writes one row per bank (or `all`) with the bytes moved and the verdict.

What the ROM itself does with addresses (kept as it is): PICT_SAVE_GO copies $1000 bytes from wB_ADR ($D000) to a picture slot of SRAM
while the stack (SP set to $DFFF by RESET) is in use, so the last bytes of every saved picture are the return addresses of the call
chain ($1CC6 in PICT_SAVE_GO, ...): with bank 0 moved they are 16 higher. When bank 0 is moved and a path differs, the check replays the
differing paths again with SRAM compared without the last 16 bytes of each 4 KB slot (the proof row). GAME_INIT calls SET_DITH_MATRIX at 00:03B5
right after storing the contrast $0A without loading it into C, which is still 0 there in the runs: the routine steps C - 1 rows, so it
reads row 256 of CONTRAST_ROWS, 1,530 bytes on, inside CHG_TIME_TBL_D (not moved); the six bytes it reads are $01 in both builds, so it
changes nothing on these paths."""
import argparse, concurrent.futures, csv, hashlib, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); PR = os.path.join(REPO, 'roms', 'prototype_debagame')
sys.path.insert(0, HERE)
import make_source
make_source.T = make_source.TREES['prototype_debagame']; make_source.MD5 = make_source.T['md5']
ap = argparse.ArgumentParser(); ap.add_argument('--banks', default='00,04'); ap.add_argument('--path', default=''); ap.add_argument('--save', default='')
ap.add_argument('--out', default=''); ap.add_argument('--shift', type=int, default=16); ap.add_argument('--jobs', type=int, default=3)
ap.add_argument('--play', nargs=4, help=argparse.SUPPRESS)          # one replay per process (the core keeps state between ROMs)
a = ap.parse_args()

if a.play:
    sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
    rom, only, save, mask = a.play
    SAVES = {'blank': bytes(0x20000)}
    if save != '-': SAVES['owner'] = open(save, 'rb').read()
    G.load_rom(rom)
    for r in csv.DictReader(open(os.path.join(PR, 'trace', 'paths_proto.csv'))):
        if (only != '-' and r['path'] not in only.split(',')) or r['save'] not in SAVES: continue
        G.reset(SAVES[r['save']])
        for t in r['keys'].split():
            k, n = t.split('*'); G.keys(int(k, 16))
            for _ in range(int(n)): G.run(1)
        G.keys(0); G.run(120)
        sr = bytearray(G.sram())
        if mask == '1':                         # the proof: the last 16 bytes of every 4 KB picture slot left out (the stack saved with the picture)
            for o in range(0xFF0, 0x20000, 0x1000): sr[o:o + 16] = bytes(16)
        h = hashlib.md5(bytes(G.peek(x) for x in list(range(0x8000, 0xA000)) + list(range(0xFE00, 0xFEA0)) + list(range(0xFF40, 0xFF4C))) + bytes(sr)).hexdigest()
        print(r['path'], '%02X' % G.peek(0xC0A0), h, flush=True)
    sys.exit(0)

SYM = {}
for l in open(os.path.join(PR, 'pocketcamera_proto.sym')):
    m = re.match(r'^([0-9a-fA-F]{2}):([0-9a-fA-F]{4}) (\S+)', l)
    if m: SYM[(int(m.group(1), 16), m.group(3))] = int(m.group(2), 16)
def move(w, b, sh):
    """Insert sh bytes in bank b of tree w and take them from its last padding block; the number of bytes that moved, 0 when not moved."""
    p = os.path.join(w, 'bank_%03x.asm' % b)
    L = open(p, encoding='utf-8').read().rstrip('\n').split('\n')
    if any(l.lstrip().startswith('ASSERT LOW(') for l in L): sh = max(sh, 256)                         # page-aligned tables: whole pages
    if b == 0:
        k0 = next(k for k, l in enumerate(L) if l.rstrip().endswith('; $0150'))
        while L[k0 - 1] and not L[k0 - 1][:1].isspace() and not L[k0 - 1].startswith(';'): k0 -= 1     # above the label(s) of $0150
        start = 0x150
    else:
        k0 = next(k for k, l in enumerate(L) if l.startswith('BankNumber_%02X_4000::' % b)) + 2           # after the label and its db
        start = 0x4001
    pads = [(k, int(m.group(2), 16)) for k, l in enumerate(L) for m in [re.match(r'^(\s+ds )\$([0-9a-f]+)(, \$[0-9a-f]{2}.*)$', l)] if m and k > k0]
    pads = [(k, n) for k, n in pads if n >= sh]
    if not pads: return 0, sh
    k, n = pads[-1]
    nxt = next(m.group(1) for l in L[k + 1:] for m in [re.match(r'^([A-Za-z_][A-Za-z0-9_]*)::?', l)] if m)   # the label after the padding
    end = SYM[(b, nxt)] - n                                                                               # where the padding starts
    L[k] = re.sub(r'ds \$[0-9a-f]+', 'ds $%x' % (n - sh), L[k], count=1) + ' ; relocation check: gives %d bytes' % sh
    L.insert(k0, '    ds %d, $00 ; relocation check: everything below moves up by %d bytes' % (sh, sh))
    open(p, 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n')
    return end - start, sh
SAVED = ['blank'] + (['owner'] if a.save else [])
PATHS = [r['path'] for r in csv.DictReader(open(os.path.join(PR, 'trace', 'paths_proto.csv'))) if r['save'] in SAVED and (not a.path or r['path'] == a.path)]
def play1(rom, path, mask):
    out = subprocess.run([sys.executable, os.path.abspath(__file__), '--play', rom, path, a.save or '-', mask], capture_output=True, text=True)
    if out.returncode: sys.exit(out.stderr[-500:])
    return out.stdout.split()
def play(rom, only=None, mask='0'):
    """One process per path, a few at a time. (Until 2026-12-20 the core kept the frame-phase accumulator of tick_hw while the LCD is off
    as a static that gb_reset did not clear, so a path replayed after another could end differently; it is now in the state.)"""
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        res = list(ex.map(lambda p: play1(rom, p, mask), only.split(',') if only else PATHS))
    return dict((r[0], r[1:]) for r in res if r)
src = os.path.join(PR, 'src'); tmp = tempfile.mkdtemp(prefix='proto_reloc_')
base = os.path.join(tmp, 'base.gb')
if make_source.build(src, base) != make_source.MD5: sys.exit('proto_relocation_check: the tree does not rebuild the image as dumped')
ref = play(base)
groups = ([[b] for b in range(64)] if a.banks == 'every' else []) + ([list(range(64))] if a.banks in ('all', 'every') else []) or [[int(x, 16)] for x in a.banks.split(',')]
rows = []
for g in groups:
    w = os.path.join(tmp, 'w'); shutil.rmtree(w, ignore_errors=True); shutil.copytree(src, w)
    moved = {b: m for b in g for m in [move(w, b, a.shift)] if m[0]}
    name = 'all (%d banks)' % len(moved) if len(g) > 1 else '%02X' % g[0]
    if not moved:
        print('%s: not moved (no padding block of %d bytes)' % (name, a.shift)); rows.append([name, 0, '', '', 'not moved', len(ref), '']); continue
    rom = os.path.join(tmp, 'moved.gb'); make_source.build(w, rom); got = play(rom)
    diff = [p for p in ref if got.get(p) != ref[p]]
    by = '/'.join(sorted(set(str(m[1]) for m in moved.values())))
    print('%s: %s (%d bytes moved by %s; %d paths; %s)' % (name, 'pass' if not diff else 'FAIL', sum(m[0] for m in moved.values()), by, len(ref),
          ', '.join(diff[:8]) + (' ...' if len(diff) > 8 else '') if diff else 'every path ends the same'), flush=True)
    rows.append([name, sum(m[0] for m in moved.values()), by, ' '.join('%02X' % b for b in moved), 'pass' if not diff else 'FAIL', len(ref), ' '.join(diff)])
    if diff and 0 in moved:                     # bank 0 moved: is every difference the stack that PICT_SAVE_GO copies with the picture?
        q0 = play(os.path.join(tmp, 'base.gb'), ','.join(diff), '1'); q1 = play(rom, ','.join(diff), '1'); d2 = [p for p in q0 if q1.get(p) != q0[p]]
        what = 'SRAM compared without the last 16 bytes of each 4 KB picture slot (the stack saved with the picture)'
        print('  proof (%s): %s (%d paths; %s)' % (what, 'pass' if not d2 else 'FAIL', len(q0), ', '.join(d2[:8]) if d2 else 'every path ends the same'), flush=True)
        rows.append(['proof of %s: %s' % (name, what), '', '', '', 'pass' if not d2 else 'FAIL', len(q0), ' '.join(d2)])
if a.out:
    with open(a.out, 'w', newline='') as f:
        wr = csv.writer(f, lineterminator='\n'); wr.writerow(['bank', 'bytes_moved', 'shift', 'banks_moved', 'verdict', 'paths', 'paths_that_differ']); wr.writerows(rows)
shutil.rmtree(tmp, ignore_errors=True)
