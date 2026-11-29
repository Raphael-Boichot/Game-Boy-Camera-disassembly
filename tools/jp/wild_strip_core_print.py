#!/usr/bin/env python3
"""Why the coverage runs never read the lateral strips of six wild frames, and whether the 48 blank tiles of each sheet are read (2026-11-29,
owner: "go as you proposed"; docs §16.24 (1)).

  tools/jp/wild_strip_core_print.py [--report roms/jp_rev_a/experiments/never_read/wild_strip_core_print.csv]      (GBCAM_ROM = the Japanese ROM)

A wild frame's sheet is flat 0xC4000 + k x 0x1800 (bank $31 on): tiles 0-279 top and bottom ($0000-$117F), the lateral strips 280-335
($1180-$14FF), 48 blank tiles 336-383 ($1500-$17FF). In the core, keys only: a five-photo save made by keys (as tools/jp/wild_frame8_gg.py),
the album, photo 1, its menu, the print screen 1C:03, Select, Down, Right, A = the wild-frame picker 1C:0D (the Japanese ROM offers 6 pages
without the CoroCoro tag), k x Right, A (preview), A (print), 2,400 frames. Done with each printer stand-in of the core: model 0 (the old
stand-in that answers every packet with $00 status) and model 1 (the replies of the real printer traces, gb_printer_model(1)). The read
coverage is cleared before the picker: per frame and model, the bytes of the three parts of its sheet read, the screens passed.
"""
import argparse, csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(); ap.add_argument('--report', default=os.path.join(os.path.dirname(os.path.dirname(HERE)), 'roms', 'jp_rev_a', 'experiments', 'never_read', 'wild_strip_core_print.csv')); a = ap.parse_args()
import lib; from lib import g
KEY = dict(Right=g.RIGHT, Left=g.LEFT, Up=g.UP, Down=g.DOWN, A=g.A, B=g.B, Select=g.SELECT, Start=g.START)
ALBUM = [('A', 4, 200), ('Left', 4, 60), ('A', 4, 200), ('A', 4, 120), ('A', 4, 120), ('A', 4, 120), ('Up', 4, 60), ('A', 4, 200)]
def tap(k, h=4, w=60): g.keys(KEY[k]); g.run(h); g.keys(0); g.run(w)
def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)
g.set_organic(1); g.reset(factory_sram()); g.L.gb_attach_printer(0); g.run(500)
for k, w in [('A', 300), ('A', 200), ('A', 300)] + [('A', 200)] * 12 + [('B', 60), ('B', 200), ('B', 200)]: tap(k, w=w)
for _ in range(8):
    if lib.cur() == (0, 1): break
    tap('B', w=200)
SAV = bytes(g.sram()); rows = []
for model in (0, 1):
    g.L.gb_printer_model(model); g.set_organic(1); g.reset(SAV); g.L.gb_attach_printer(1); g.run(500)
    for k, h, w in ALBUM: tap(k, h, w)
    assert lib.cur() == (0x1C, 0x03), lib.cur()
    snap = g.snapshot()
    for k in range(6):
        g.restore(snap); g.L.gb_attach_printer(1); g.L.gb_cov_clear()
        for x in ('Select', 'Down', 'Right'): tap(x, 4, 60)
        tap('A', 4, 200)
        for _ in range(k): tap('Right', 4, 60)
        page = g.peek(0xD5FF); tap('A', 4, 300); tap('A', 4, 300); seq = []
        for _ in range(40):
            g.run(60); c = '%02X:%02X' % lib.cur()
            if not seq or seq[-1] != c: seq.append(c)
        dr = g.cov_dread(); b = 0xC4000 + k * 0x1800
        part = lambda s, e: int((dr[b + s:b + e] != 0).sum())
        rows.append([model, k, page, part(0, 0x1180), part(0x1180, 0x1500), part(0x1500, 0x1800), ' '.join(seq)])
        print('model %d frame idx %d (page %d): top/bottom %d/4480, strips %d/896, blank tiles %d/768; %s' % tuple(rows[-1]), flush=True)
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['printer_model', 'frame_idx', 'page', 'top_bottom_read', 'strips_read', 'blank_tiles_read', 'screens']); w.writerows(rows)
