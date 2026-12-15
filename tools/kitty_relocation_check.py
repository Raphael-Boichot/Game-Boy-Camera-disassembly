#!/usr/bin/env python3
"""Hello Kitty: relocation check of roms/hello_kitty/src/ in the core (2026-12-15; the Japanese tree has tools/relocation_test.py).

  tools/kitty_relocation_check.py [--banks 02,06 | --banks all] [--path NAME]

For each bank asked (or all of them at once with `all`), a copy of the tree gets 16 bytes (256 when the bank has page-aligned tables)
inserted after its SECTION line and taken from its end padding, so that everything in the bank moves; it is built (tools/make_source.py
build), then every organic path of trace/paths_kitty.csv (or only --path) is replayed in the core on the original build and on the
moved one (save formatted by the core, Kitts 999999, as tools/kitty_forced_runs.py; 120 free frames after the keys), and the end is
compared: mode and state, and an md5 of VRAM, OAM and the LCD registers. A bank passes when every path ends the same. Needs rgbds on
the PATH and the core library (coverage/build.sh)."""
import argparse, csv, hashlib, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
sys.path.insert(0, HERE)
import make_source
make_source.T = make_source.TREES['hello_kitty']; make_source.MD5 = make_source.T['md5']
ap = argparse.ArgumentParser(); ap.add_argument('--banks', default='02,06'); ap.add_argument('--path', default='')
ap.add_argument('--play', nargs=2, help=argparse.SUPPRESS)          # one replay per process (the core keeps state between ROMs)
a = ap.parse_args()

if a.play:
    sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
    rom, only = a.play
    BIT = dict(A=1, B=2, Select=4, Start=8, Right=0x10, Left=0x20, Up=0x40, Down=0x80)
    def cm(b): return ((b << 4) | (b >> 4)) & 0xFF
    def tap(k):
        if k == '-': return [0] * 98
        ks, n = (k.split('*') + [None])[:2]; b = cm(sum(BIT[x] for x in ks.split('+')))
        return [b] * int(n) if n else [b] * 8 + [0] * 90
    G.load_rom(rom); G.reset(bytes(0x20000)); G.run(600); base = bytearray(bytes(G.sram()))
    KITTS = bytes(base[:0x100A]) + b'\x99\x99\x99' + bytes(base[0x100D:])
    for r in csv.DictReader(open(os.path.join(KD, 'trace', 'paths_kitty.csv'))):
        if r['kind'] != 'organic' or (only != '-' and r['path'] != only): continue
        try: keys = [x for t in r['keys'].split(':', 1)[-1].split() for x in tap(t)]
        except KeyError: continue                     # a path with a token that is not a key (a poke): not replayed here
        G.load_rom(rom); G.reset(KITTS); G.run(700)
        if r['keys'].startswith('photo:'):
            for k in [x for t in 'A A A B'.split() for x in tap(t)]: G.keys(k); G.run(1)
        for k in keys: G.keys(k); G.run(1)
        G.keys(0); G.run(120)
        h = hashlib.md5(bytes(G.peek(x) for x in list(range(0x8000, 0xA000)) + list(range(0xFE00, 0xFEA0)) + list(range(0xFF40, 0xFF4C)))).hexdigest()
        print(r['path'], '%02X:%02X' % (G.peek(0xFF8D), G.peek(0xFF8E)), h, flush=True)
    sys.exit(0)

def move(w, b, sh=16):
    p = os.path.join(w, 'bank_%03x.asm' % b)
    if b == 0 or not os.path.exists(p): return False
    L = open(p, encoding='utf-8').read().rstrip('\n').split('\n')
    sec = next(k for k, l in enumerate(L) if l.startswith('SECTION')); last = max(k for k, l in enumerate(L) if l.strip())
    m = re.match(r'^(\s+ds )\$([0-9a-f]+)(, \$[0-9a-f]{2}.*)$', L[last])
    if any(l.lstrip().startswith('ASSERT LOW(') for l in L): sh = 256
    if not m or int(m.group(2), 16) < sh: return False
    L[last] = '%s$%x%s' % (m.group(1), int(m.group(2), 16) - sh, m.group(3))
    L.insert(sec + 1, '    ds %d, $00 ; relocation check' % sh)
    open(p, 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n'); return True
def play(rom):
    out = subprocess.run([sys.executable, os.path.abspath(__file__), '--play', rom, a.path or '-'], capture_output=True, text=True)
    if out.returncode: sys.exit(out.stderr[-500:])
    return dict((l.split()[0], l.split()[1:]) for l in out.stdout.strip().split('\n') if l)
src = os.path.join(KD, 'src'); tmp = tempfile.mkdtemp(prefix='kitty_reloc_')
base = os.path.join(tmp, 'base.gb'); make_source.build(src, base); ref = play(base)
groups = [list(range(1, 64))] if a.banks == 'all' else [[int(x, 16)] for x in a.banks.split(',')]
for g in groups:
    w = os.path.join(tmp, 'w'); shutil.rmtree(w, ignore_errors=True); shutil.copytree(src, w)
    moved = [b for b in g if move(w, b)]
    if not moved: print('%s: not moved (no end padding)' % ','.join('%02X' % b for b in g)); continue
    rom = os.path.join(tmp, 'moved.gb'); make_source.build(w, rom); got = play(rom)
    diff = [p for p in ref if got.get(p) != ref[p]]
    print('%s: %s (%d paths; %s)' % ('all (%d banks)' % len(moved) if a.banks == 'all' else '%02X' % g[0], 'pass' if not diff else 'FAIL', len(ref),
                                       ', '.join(diff[:8]) + (' ...' if len(diff) > 8 else '') if diff else 'every path ends the same'), flush=True)
shutil.rmtree(tmp, ignore_errors=True)
