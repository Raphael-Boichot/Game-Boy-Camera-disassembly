#!/usr/bin/env python3
"""The prototype's four face drawings (Unused_TCRF_FaceDrawing1-4_FACE5-8, bank $06) against the View menu animation of the
retail ROMs (2026-11-30): roms/prototype_debagame/assets/face_frames_vs_retail.png.

  tools/proto_face_frames.py PROTO.gb JP.gb [--us US.gb --gold GOLD.gb] [--out PNG]

The retail View menu (mode $02, 07:51AC in JP) loads the tile set 13:4000-57FF and animates its picture with eight tile maps
(ViewMenu_AnimateBackground_Map53A6: frames 0-7, one every 8 frames; 12 rows copied to $9840). Frames 4-7 are the four drawings
of the prototype: the face sucked into the black mouth and coming back. For each drawing the tool
  - aligns the drawing (128x112, bank $06) on the retail frame by its bounding box, and counts the pixels that differ;
  - matches the proto tiles (16 bytes) with the retail tiles that the frame's map puts at the same place (C, ROM bytes);
  - takes frames 4-7 from BGB (JP ROM, blank SRAM, title A, Left, A; shots taken 150 frames and more after entering, until the picture is frames 4..7) for the sheet.
Rows of the sheet: the prototype drawing; the retail frame in BGB, same crop; the differing pixels in black (inside the
drawing's bounding box, where they are counted).
The map tables are read at the same address in the three retail ROMs (the international and Gold ROMs give the same maps and
tiles: the tool checks it when given them). Evidence: C (bytes, BGB).
"""
import argparse, os, sys, hashlib, tempfile
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); sys.path.insert(0, os.path.join(HERE, 'jp'))
ap = argparse.ArgumentParser(); ap.add_argument('proto'); ap.add_argument('jp'); ap.add_argument('--us'); ap.add_argument('--gold')
ap.add_argument('--out', default=os.path.join(REPO, 'roms', 'prototype_debagame', 'assets', 'face_frames_vs_retail.png'))
ap.add_argument('--no-bgb', action='store_true', help='skip the BGB shots (numbers only)'); a = ap.parse_args()
P = open(a.proto, 'rb').read(); J = open(a.jp, 'rb').read()
fl = lambda b, ad: b * 0x4000 + ad - 0x4000
SH = (255, 170, 85, 0)
def tile_img(d):
    im = np.zeros((8, 8), np.uint8)
    for y in range(8):
        lo, hi = d[2 * y], d[2 * y + 1]
        for x in range(8): im[y, x] = SH[((lo >> (7 - x)) & 1) | (((hi >> (7 - x)) & 1) << 1)]
    return im
PROTO = [(0x4001, 'FACE5'), (0x4E01, 'FACE6'), (0x5C01, 'FACE7'), (0x6A01, 'FACE8')]
def proto_pic(ad):
    im = np.zeros((112, 128), np.uint8); raw = []
    for t in range(224):
        d = P[fl(6, ad) + t * 16:][:16]; raw.append(d); im[(t // 16) * 8:(t // 16) * 8 + 8, (t % 16) * 8:(t % 16) * 8 + 8] = tile_img(d)
    return im, raw
# per ROM: the `ld hl, table` of ViewMenu_AnimateBackground, the frame table (dwb: address, bank), the base map of the Init
LAYOUT = {'jp': (0x5391, 0x53A6, 0x5580), 'intl': (0x5353, 0x5368, 0x5340)}   # international and Gold share bank 7's layout
def retail(R, kind='jp'):
    # Mode02_State00_Init: tile set 13:4000/4800/5000 -> $9000/$8800/$8000; base map bank $26
    ld, tbl, bm = LAYOUT[kind]
    assert R[fl(7, ld):fl(7, ld + 3)] == bytes([0x21, tbl & 0xFF, tbl >> 8]), 'ViewMenu_AnimateBackground not at 07:%04X' % ld
    v = bytearray(0x1800); v[0x1000:0x1800] = R[fl(0x13, 0x4000):][:0x800]; v[0x800:0x1000] = R[fl(0x13, 0x4800):][:0x800]; v[0:0x800] = R[fl(0x13, 0x5000):][:0x800]
    base = R[fl(0x26, bm):][:0x2C0]; frames = []
    for f in range(8):
        e = R[fl(7, tbl) + 3 * f:][:3]; ad, bk = e[0] | e[1] << 8, e[2]
        m = bytearray(base); m[0x40:0x1C0] = R[fl(bk, ad):][:0x180]; frames.append(((bk, ad), m))
    def tdata(t, row):   # rows 10 and below: the STAT split at line $50 switches the BG to $8000 tile data
        o = t * 16 if row >= 10 else (0x1000 + t * 16 if t < 128 else 0x800 + (t - 128) * 16)
        return bytes(v[o:o + 16])
    return frames, tdata
def render(m, tdata):
    im = np.zeros((144, 160), np.uint8)
    for r in range(18):
        for c in range(20): im[r * 8:r * 8 + 8, c * 8:c * 8 + 8] = tile_img(tdata(m[r * 32 + c], r))
    return im
frames, tdata = retail(J)
for nm, path in (('international', a.us), ('Gold', a.gold)):
    if path:
        f2, t2 = retail(open(path, 'rb').read(), 'intl')
        # the picture window only (rows 2-13, columns 4-15): the side labels and the off-screen columns differ (English text)
        same = all((render(x[1], tdata)[16:112, 32:128] == render(y[1], t2)[16:112, 32:128]).all() for x, y in zip(frames, f2))
        print('%s ROM: the eight frames show the same picture as JP: %s' % (nm, same)); assert same
rows = []
for i, (ad, nm) in enumerate(PROTO):
    pic, raw = proto_pic(ad); ys, xs = np.where(pic != 170); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; q = pic[y0:y1, x0:x1]
    best = None
    for f, (src, m) in enumerate(frames):
        r = render(m, tdata)
        for dy in range(144 - q.shape[0] + 1):
            for dx in range(160 - q.shape[1] + 1):
                d = int((q != r[dy:dy + q.shape[0], dx:dx + q.shape[1]]).sum())
                if best is None or d < best[0]: best = (d, f, dx - x0, dy - y0)
    d, f, ox, oy = best; src, m = frames[f]
    same_tiles = n = None
    if ox % 8 == 0 and oy % 8 == 0:      # same tile grid: compare tile by tile
        n = same_tiles = 0
        for t in range(224):
            if len(set(tile_img(raw[t]).flat)) == 1: continue       # one shade: the grey ground
            r, c = t // 16 + oy // 8, t % 16 + ox // 8
            if not (0 <= r < 18 and 0 <= c < 20): continue
            n += 1; same_tiles += raw[t] == tdata(m[r * 32 + c], r)
    print('%s (06:%04X): retail frame %d (map %02X:%04X), offset (%+d,%+d) px, %d of %d drawn pixels differ (%.1f %%)%s' % (
        nm, ad, f, src[0], src[1], ox, oy, d, q.size, 100 * d / q.size,
        '; tile grid aligned, %d of %d non-blank tiles byte-equal' % (same_tiles, n) if n is not None else '; not on the same tile grid (redrawn)'))
    rows.append((nm, ad, pic, f, ox, oy, d, q.size, (y0, y1, x0, x1)))
if a.no_bgb: sys.exit(0)
import bgb_run as B, menu_screen_gif as M
work = tempfile.mkdtemp(prefix='proto_faces_'); blank = os.path.join(work, 'blank.sav'); open(blank, 'wb').write(bytes(0x20000))
shots = {}
from concurrent.futures import ThreadPoolExecutor
def one(wait):           # bgb_run's `free` comes before the keys: the time on the View menu is the wait after the last A
    res = B.run(a.jp, blank, os.path.join(work, 'f%03d' % wait), [('A', 4, 400), ('Left', 4, 100), ('A', 4, wait)], free=200, tail=0)
    w = res['st']['WRAM']; assert (w[0x15CE], w[0x15CF]) == (0x02, 0x01), 'not on the View menu'
    return np.array(SH, np.uint8)[M.shot(res['shot'])]
for start in range(150, 1200, 96):           # waits in batches of 16 runs until frames 4-7 are all caught
    with ThreadPoolExecutor(8) as ex: got = list(ex.map(one, range(start, start + 96, 6)))
    for sh in got:
        for f in range(4, 8):                # the picture window (columns 4-15): the cursor sprite is outside it
            if f not in shots and (sh[16:112, 32:128] == render(frames[f][1], tdata)[16:112, 32:128]).all(): shots[f] = sh
    if len(shots) == 4: break
assert len(shots) == 4, 'BGB shots found for frames %s only' % sorted(shots)
S = 2; W, H = 128, 112; out = Image.new('L', ((W + 12) * 4 * S, (H * 3 + 60) * S), 255); dr = ImageDraw.Draw(out)
for i, (nm, ad, pic, f, ox, oy, d, size, (y0, y1, x0, x1)) in enumerate(rows):
    X = i * (W + 12) * S; crop = shots[f][oy:oy + H, ox:ox + W] if oy >= 0 and ox >= 0 else None
    diff = np.full_like(pic, 255); diff[y0:y1, x0:x1] = np.where(pic[y0:y1, x0:x1] != crop[y0:y1, x0:x1], 0, 255)   # inside the drawing's box, as counted
    for k, im in enumerate((pic, crop, diff)):
        out.paste(Image.fromarray(im).resize((W * S, H * S), Image.NEAREST), (X, (k * (H + 16) + 14) * S))
    dr.text((X, 2), '%s 06:%04X' % (nm, ad), fill=0); dr.text((X, (H + 16) * S + 2), 'retail frame %d (BGB)' % f, fill=0)
    dr.text((X, 2 * (H + 16) * S + 2), '%d px differ (%.1f %%)' % (d, 100 * d / size), fill=0)
out.save(a.out, optimize=True); print('wrote', a.out)
