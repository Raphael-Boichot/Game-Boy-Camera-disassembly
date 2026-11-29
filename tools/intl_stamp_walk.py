#!/usr/bin/env python3
"""Every page of every stamp category of the international, Gold (or, since 2026-11-29, Japanese) ROM walked with the keys only, in the project's core (ROADMAP item 17,
2026-11-29: "the other pages of the international stamp category 3 (Mario and Luigi), never walked", docs §16.6).

  tools/intl_stamp_walk.py ROM [--tag us|gold] [--sheet roms/us_eu/assets/stamp_pages_us.png] [--report roms/us_eu/assets/stamp_pages_us.csv]

The palette (mode $11 state 3, C from the runs): the stamp grid on the left, the category column on the right; Right from the grid's
right edge puts the cursor on the column ($D614 = 1), Down / Up there change the category $D63D, Left goes back to the grid ($D614 = 0);
in the grid Down past the bottom row scrolls one row ($D63E, the "page" of Stamp_LoadPageGfx) until the category's last row; the stamp
under the cursor is $D63F; A takes it (state 4, placement), Start opens the palette again with the cursor kept.
The run: a five-photo save made by keys (as tools/jp/wild_frame8_gg.py), title, Select, A (DOODLE), A (STAMP), A until the placement
state, Start (the palette); for each category: the column, Down to it, Left into the grid, then Down until $D63E stops growing, the
screen kept at every row; on every row each stamp is taken (A, then Start back) so that its graphics and mask are loaded. Every key is a
press (4 frames held, 40-60 free), no poke. Writes a sheet of the palette at each row of each category (and SHEET_cat3.png, the pages of category 3) and a CSV (category, rows,
stamps taken, the sheet bytes of Stamp_PageGfxTbl read, the ROM ranges of the stamps' graphics read).
"""
import argparse, csv, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); sys.path.insert(0, os.path.join(HERE, 'jp'))
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--tag', default='us', choices=['us', 'gold', 'jp'])
ap.add_argument('--sheet'); ap.add_argument('--report'); ap.add_argument('--ball', type=lambda x: int(x, 16), help='high byte of the BALL best score (SRAM $10CA, BCD) written into the save made by keys, both copies of the settings block with their checksums (a save edit, like the synthetic saves); the Japanese category 2 has 4 + min(it, 5) pages (04:5827)'); ap.add_argument('--union', help='write the union of the ROM bytes read while walking (numpy .npy, flat offsets)'); ap.add_argument('--cats', default='all', help='comma-separated category numbers (default all)'); a = ap.parse_args()
F = dict(us='us_eu', gold='gold', jp='jp_rev_a')[a.tag]
SHEET = a.sheet or os.path.join(REPO, 'roms', F, 'assets', 'stamp_pages_%s.png' % a.tag); REP = a.report or os.path.join(REPO, 'roms', F, 'assets', 'stamp_pages_%s.csv' % a.tag)
os.environ['GBCAM_ROM'] = os.path.abspath(a.rom)
import lib; from lib import g
from PIL import Image, ImageDraw
KEY = dict(Right=g.RIGHT, Left=g.LEFT, Up=g.UP, Down=g.DOWN, A=g.A, B=g.B, Select=g.SELECT, Start=g.START)
ROM = open(a.rom, 'rb').read()
def o(b, ad): return b * 0x4000 + ad - 0x4000
END = 0x539D if a.tag == 'jp' else 0x5391        # Stamp_PageGfxTbl (04:5337) ends where Stamp_CatIconSrcTbl1 starts (04:5391 here, 04:539D in the Japanese ROM)
NCAT = (END - 0x5337) // 6                         # 15 categories in the international and Gold ROMs, 17 in the Japanese one
assert NCAT == (17 if a.tag == 'jp' else 15), NCAT
def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)
def tap(k, w=60): g.keys(KEY[k]); g.run(4); g.keys(0); g.run(w)
def make_photos5():
    g.set_organic(1); g.reset(factory_sram()); g.L.gb_attach_printer(0); g.run(500)
    for k, w in [('A', 300), ('A', 200), ('A', 300)] + [('A', 200)] * 12 + [('B', 60), ('B', 200), ('B', 200)]: tap(k, w)
    for _ in range(8):
        if lib.cur() == (0, 1): break
        tap('B', 200)
    return bytes(g.sram())
def V(): return dict(foc=g.peek(0xD614), cat=g.peek(0xD63D), row=g.peek(0xD63E), item=g.peek(0xD63F))
sav = make_photos5()
if a.ball is not None:
    sys.path.insert(0, HERE); import sram_analyze as S
    b = bytearray(sav)
    for base in (0x1000, 0x10D9): b[base + 0xCA] = a.ball; b[base + 0xD7:base + 0xD9] = S.ck(b, base, 0xD7)
    sav = bytes(b)
g.set_organic(1); g.reset(sav); g.L.gb_cov_clear(); g.run(500)
tap('A', 200); tap('Select', 60); tap('A', 250)
for _ in range(8):
    if lib.cur() == (0x11, 4): break
    tap('A', 200)
assert lib.cur() == (0x11, 4), ('not the stamp placement', lib.cur())
tap('Start', 200); assert lib.cur() == (0x11, 3), lib.cur()
cats = list(range(NCAT)) if a.cats == 'all' else [int(x) for x in a.cats.split(',')]
rows, shots = [], []; UNION = np.zeros(len(ROM), bool)
for c in cats:
    for _ in range(12):                               # to the column
        if V()['foc'] == 1: break
        tap('Right', 40)
    for _ in range(40):
        if V()['cat'] == c: break
        tap('Down' if V()['cat'] < c else 'Up', 40)
    if V()['cat'] != c:                               # a category the column does not offer with this save (the Japanese ROM: locked ones)
        rows.append([c, '', '', '', 'not offered', 0, 0, 0]); print('category %2d: not offered with this save' % c, flush=True); continue
    tap('Left', 40)                                   # into the grid
    for _ in range(4): tap('Left', 40)                # the left edge
    for _ in range(4): tap('Up', 40)                  # the top row (no scroll: the row byte is kept per category)
    g.L.gb_cov_clear(); seen_rows, taken = [], set(); last_row = None
    for step in range(60):
        r = V()['row']
        if r != last_row:
            seen_rows.append(r); g.run(30); shots.append(('cat %d row %d' % (c, r), lib.R.screen(g))); last_row = r
            for _ in range(6):                        # every stamp of the top row of this scroll position: A takes it, Start back
                it = V()['item']; tap('A', 120)
                if lib.cur() == (0x11, 4): taken.add(it); tap('Start', 200)
                before = V()['item']; tap('Right', 40)
                if V()['item'] == before or V()['foc'] == 1:
                    if V()['foc'] == 1: tap('Left', 40)
                    break
            for _ in range(6): tap('Left', 40)
        before = (V()['row'], V()['item']); tap('Down', 40)
        if (V()['row'], V()['item']) == before: break
        if V()['row'] == before[0]: continue          # moved down inside the visible rows
    rec = ROM[o(4, 0x5337) + 6 * c:o(4, 0x5337) + 6 * c + 6]; bank, ptr, blk = rec[2], rec[0] | rec[1] << 8, rec[3] | rec[4] << 8
    dr = g.cov_dread(); s0 = o(bank, ptr) if ptr >= 0x4000 else ptr; UNION[:] |= (dr != 0)
    nread = int((dr[s0:s0 + blk * (max(seen_rows) + rec[5])] != 0).sum())
    rows.append([c, '%02X:%04X' % (bank, ptr), blk, rec[5], ' '.join(map(str, seen_rows)), max(seen_rows) + 1, len(taken), nread])
    print('category %2d: sheet %02X:%04X, rows %s, %d stamps taken, %d sheet bytes read' % (c, bank, ptr, rows[-1][4], len(taken), nread), flush=True)
    for _ in range(12):
        if V()['foc'] == 1: break
        tap('Right', 40)
if a.union: np.save(a.union, UNION)
os.makedirs(os.path.dirname(SHEET), exist_ok=True)
W, H, PER = 160 * 2, 144 * 2 + 18, 6
im = Image.new('L', (W * PER, H * ((len(shots) + PER - 1) // PER)), 255); d = ImageDraw.Draw(im)
for i, (lb, s) in enumerate(shots):
    x0, y0 = (i % PER) * W, (i // PER) * H
    im.paste(Image.fromarray(s.astype('uint8')).resize((320, 288), Image.NEAREST), (x0, y0 + 18)); d.text((x0 + 4, y0 + 3), lb, fill=0)
im.save(SHEET, optimize=True)
c3 = [x for x in shots if x[0].startswith('cat 3 ')]                  # the category of the open point: its pages side by side
if c3:
    im3 = Image.new('L', (W * len(c3), H), 255); d3 = ImageDraw.Draw(im3)
    for i, (lb, sc) in enumerate(c3):
        im3.paste(Image.fromarray(sc.astype('uint8')).resize((320, 288), Image.NEAREST), (i * W, 18)); d3.text((i * W + 4, 3), 'category 3, page %d of %d' % (i + 1, len(c3)), fill=0)
    im3.save(SHEET.replace('.png', '_cat3.png'), optimize=True)
with open(REP, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['category', 'sheet', 'block_bytes', 'blocks', 'rows_seen', 'rows', 'stamps_taken', 'sheet_bytes_read']); w.writerows(rows)
print('intl_stamp_walk %s: %d categories -> %s, %s' % (a.tag, len(rows), os.path.relpath(SHEET, REPO), os.path.relpath(REP, REPO)))
