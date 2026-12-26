#!/usr/bin/env python3
"""Which bytes of the RAM the game touches in the runs: the evidence of the "never touched" lists of docs/ram_tables_*.md.

  python3 tools/ram_touch.py build                       build the logging core (coverage/src/gbcov.c with -DRAMLOG) into WORK/libgbcov_ram.so
  python3 tools/ram_touch.py extras TAG                  the scripted runs of a ROM (sensor scenarios, link exchange, the Hello Kitty tools) -> WORK/TAG.extras.bin
  python3 tools/ram_touch.py merge TAG [DUMP ...]        merge the dumps (default WORK/TAG.*.bin) into roms/<rom>/wram/ram_touch_TAG.csv
  (--work DIR, default /root/work/ram; --roms DIR, default /root/work/roms)

The long runs are those of the coverage: with the logging core named by GBCAM_CORE and a dump file by GBCAM_RAMLOG,
  GBCAM_CORE=WORK/libgbcov_ram.so GBCAM_RAMLOG=WORK/jp.replay.bin python3 coverage/tools/rerun_rom.py jp replay
(replay for the three retail ROMs, fuzz for the five, damaged for the self-repair paths). Only organic runs count: keys, saves and cable, no poke.

For every byte of the SRAM (flat 00000-1FFFF), the WRAM (C000-DFFF) and the HRAM (FF80-FFFE) a dump holds the first instruction that read it and the first
six different instructions that wrote it. The table keeps, per range of bytes with the same answer: read (1 / 0), written (1 / 0), and the routines
that only clear memory (CLEARS: power-on, start of the sound driver), which do not count as a write: a byte that only they touch holds nothing.
"""
import argparse, csv, glob, os, subprocess, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
FOLDER = {'jp': 'jp_rev_a', 'us': 'us_eu', 'gold': 'gold', 'kitty': 'hello_kitty', 'proto': 'prototype_debagame'}
ROM = {'jp': 'pocketcamera_jp.gb', 'us': 'gbcam_us.gb', 'gold': 'gbcam_gold.gb', 'kitty': 'pocketcamera_kitty.gb', 'proto': 'pocketcamera_proto.gb'}
N = 0x22080
# the clear loops, (bank << 16) | address of the store
CLEARS = {'jp': (0x000440, 0x1F5347), 'us': (0x000463, 0x1F5352), 'gold': (0x000463, 0x1F5352), 'kitty': (0x0001FF, 0x0F5317), 'proto': (0x00017B, 0x000188, 0x00019D, 0x000399)}

def addr(i): return ('SRAM', i) if i < 0x20000 else ('WRAM', 0xC000 + i - 0x20000) if i < 0x22000 else ('HRAM', 0xFF80 + i - 0x22000)
def load(files):
    r = np.zeros(N, np.uint32); w = []
    for f in files:
        d = np.fromfile(f, np.uint32)
        if d.size % (7 * N): sys.exit('%s: not a whole number of dumps' % f)
        for k in d.reshape(-1, 7, N): r = np.where(r == 0, k[0], r); w.append(k[1:])
    return r & 0x7FFFFFFF, r != 0, np.concatenate(w)
def writers(w):
    """Per byte, the set of writing instructions."""
    s = [set() for _ in range(N)]
    for row in w:
        for i in np.nonzero(row)[0]: s[i].add(int(row[i]) & 0x7FFFFFFF)
    return s

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('cmd', choices=['build', 'extras', 'merge']); ap.add_argument('tag', nargs='?', choices=list(FOLDER)); ap.add_argument('dumps', nargs='*')
    ap.add_argument('--work', default='/root/work/ram'); ap.add_argument('--roms', default='/root/work/roms'); a = ap.parse_args(); os.makedirs(a.work, exist_ok=True)
    core = os.path.join(a.work, 'libgbcov_ram.so')
    if a.cmd == 'build':
        subprocess.check_call(['cc', '-O2', '-shared', '-fPIC', '-DRAMLOG', '-o', core, os.path.join(REPO, 'coverage', 'src', 'gbcov.c'), '-lm']); print(core)
    elif a.cmd == 'extras':
        rom = os.path.join(a.roms, ROM[a.tag]); out = os.path.join(a.work, 'out_' + a.tag); os.makedirs(out, exist_ok=True); o = lambda n: os.path.join(out, n)
        saves = '/root/work/saves_' + {'kitty': 'kitty', 'proto': 'proto'}.get(a.tag, 'synth')
        jobs = [['sensor_model_scenarios.py', a.tag, rom, saves, '--out-dir', out]]
        if a.tag in ('jp', 'us', 'gold'): jobs.append(['core_link_retail.py', a.tag, rom, saves, '--out', o('link.npz'), '--report', o('link.csv')])
        if a.tag == 'kitty':
            jobs += [['kitty_core_paths.py', rom, '--out', o('paths.npz'), '--forced-out', o('forced.npz'), '--report', o('paths.csv')],
                     ['kitty_core_link.py', rom, '--out', o('link.npz'), '--report', o('link.csv'), '--shots', o('link.png')],
                     ['kitty_rare_runs.py', rom, '--out', o('rare.npz'), '--report', o('rare.csv'), '--shots', o('rare.png')],
                     ['kitty_stamp_sweep.py', rom, '--out', o('stamps.npz'), '--report', o('stamps.csv')]]
        env = dict(os.environ, GBCAM_CORE=core, GBCAM_RAMLOG=os.path.join(a.work, a.tag + '.extras.bin'))
        for j in jobs: print('ram_touch:', j[0], 'exit', subprocess.run([sys.executable, os.path.join(HERE, j[0])] + j[1:], env=env, cwd=REPO).returncode, flush=True)
    else:
        files = a.dumps or sorted(glob.glob(os.path.join(a.work, a.tag + '.*.bin')))
        r, isr, w = load(files); ws = writers(w); clr = set(CLEARS[a.tag]); rows = []
        for i in range(N - 1):
            area, ad = addr(i); real = ws[i] - clr if area != 'SRAM' else ws[i]
            k = (area, int(isr[i]), int(bool(real)), int(bool(ws[i])))
            if rows and rows[-1][0] == k and rows[-1][2] == ad - 1: rows[-1][2] = ad
            else: rows.append([k, ad, ad])
        out = os.path.join(REPO, 'roms', FOLDER[a.tag], 'wram', 'ram_touch_%s.csv' % a.tag)
        with open(out, 'w', newline='') as f:
            c = csv.writer(f, lineterminator='\n'); c.writerow(['area', 'start', 'end', 'bytes', 'read', 'written', 'cleared_only'])
            for (area, rd, wr, any_), s, e in rows: c.writerow([area, '%0*X' % (5 if area == 'SRAM' else 4, s), '%0*X' % (5 if area == 'SRAM' else 4, e), e - s + 1, rd, wr, int(any_ and not wr)])
        import collections
        big = collections.Counter(x for s in ws[0x20000:] for x in s)
        print('ram_touch %s: %d dumps, %d ranges -> %s' % (a.tag, len(files), len(rows), os.path.relpath(out, REPO)))
        print('  widest writers of the WRAM / HRAM:', ', '.join('%02X:%04X %d' % (x >> 16, x & 0xFFFF, n) for x, n in big.most_common(12)))
