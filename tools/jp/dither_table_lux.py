#!/usr/bin/env python3
"""Which scene brightness selects each dither table of bank $0A: the live view at a sweep of lights in the core's sensor model (2026-11-29,
owner: "you can test that"; docs §7, §18 table of the dither sources).

  tools/jp/dither_table_lux.py [--report sensor/dither_table_lux.csv]      (GBCAM_ROM = the Japanese ROM)

The code (§7): the matrix writer takes `0A:7C20` unless the active gain $D587 equals $D589 (the gain of band 2), then `0A:7C60`; `0A:7CA0` is
read by no code. The run: a factory-calibrated synthetic save (the vector of tools/jp/wild_frame8_gg.py), power-on, A x 3 = the shooting
screen (mode $14), a uniform daylight scene of L lux (gbcov.face_lux: 18 % grey, the owner's lens), 900 frames for the auto-exposure to
settle, the read coverage checked in 5-frame windows from power-on (the matrix is rewritten only when the band changes): which tables were read
from power-on, the table read last (the one in use), and the gain $D587, $D588, $D589 at the end. Keys only; the light is the scene of the model.
"""
import argparse, csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(); ap.add_argument('--report', default=os.path.join(os.path.dirname(os.path.dirname(HERE)), 'sensor', 'dither_table_lux.csv')); a = ap.parse_args()
import lib; from lib import g
def o(b, ad): return b * 0x4000 + ad - 0x4000
def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)
SAV = factory_sram(); rows = []; last = 'none'
TB = {'7C20': o(0x0A, 0x7C20), '7C60': o(0x0A, 0x7C60), '7CA0': o(0x0A, 0x7CA0)}
for lux in (0.3, 1, 3, 10, 30, 100, 300, 1000, 3000, 10000, 30000, 100000):
    used, last = set(), 'none'                         # the matrix is written when the band changes: windows of a few frames from power-on, the last table read
    def win(n, step=5):
        global last
        for _ in range(n // step):
            g.L.gb_cov_clear(); g.run(step); dr = g.cov_dread()
            w = [k for k, v in TB.items() if (dr[v:v + 0x40] != 0).any()]
            used.update(w); last = w[-1] if w else last
    g.set_organic(1); g.reset(SAV); g.L.gb_attach_printer(0); g.cam_light(lux, 'daylight'); win(500)
    for w in (300, 200, 300): g.keys(g.A); g.run(4); g.keys(0); win(w)
    ok = lib.cur()[0] == 0x14
    win(1200)
    reads = {k: int(k in used) for k in TB}
    r = dict(scene_lux=lux, screen='%02X:%02X' % lib.cur(), D587=g.peek(0xD587), D588=g.peek(0xD588), D589=g.peek(0xD589),
             table_in_use=last, **{'read_' + k: n for k, n in reads.items()})
    rows.append(r); print(r, '' if ok else '(not the shooting screen)', flush=True)
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator='\n'); w.writeheader(); w.writerows(rows)
print('dither_table_lux: %d lights -> %s' % (len(rows), os.path.relpath(a.report, os.path.dirname(os.path.dirname(HERE)))))
