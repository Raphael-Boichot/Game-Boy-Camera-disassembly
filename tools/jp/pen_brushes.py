#!/usr/bin/env python3
"""The 16 brushes of the pen tool (mode $10): 4 sizes ($D60C) x 4 patterns ($D60D), drawn from their blit descriptors (2026-11-29, owner:
"go as you proposed"; docs §2 `$D60D`, §16.25 `27:4AB0`).

  tools/jp/pen_brushes.py ROM [--out roms/jp_rev_a/experiments/unidentified/pen_brushes.png]

Pen_Draw (04:6630) takes the byte table Pen_Draw_Tbl6650[4 x size + pattern] as an offset from its own entry to an 8-byte descriptor for
Blit_SpriteToBg (00:1EA4): two bytes, then a far pointer {lo, hi, bank} to the picture (A) and, when bit 7 of the first byte is clear, a second one (B; the
first byte is $88 with one source, $08 with two). The sheet draws A of each descriptor as an 8 x 8 2bpp tile and B as an 8-byte 1bpp mask (the descriptors' second byte is 8; grey ramp, not a BGB capture), and lists where each points.
"""
import argparse, os
from PIL import Image, ImageDraw
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--out', default=os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'roms', 'jp_rev_a', 'experiments', 'unidentified', 'pen_brushes.png')); a = ap.parse_args()
R = open(a.rom, 'rb').read()
def o(b, ad): return b * 0x4000 + ad - 0x4000
def mask(off):                                    # an 8-byte 1bpp mask (Pen_LargeMask0-3, 19:7FE0-7FFF)
    im = Image.new('L', (8, 8))
    for y in range(8):
        for x in range(8): im.putpixel((x, y), 0 if (R[off + y] >> (7 - x)) & 1 else 255)
    return im
def tile(off):
    im = Image.new('L', (8, 8))
    for y in range(8):
        lo, hi = R[off + 2 * y], R[off + 2 * y + 1]
        for x in range(8): im.putpixel((x, y), (255, 170, 85, 0)[((lo >> (7 - x)) & 1) | (((hi >> (7 - x)) & 1) << 1)])
    return im
T = o(4, 0x6650); S = 6
im = Image.new('L', (4 * (2 * 8 * S + 30), 4 * (8 * S + 34) + 10), 255); d = ImageDraw.Draw(im)
for i in range(16):
    p = T + i + R[T + i]; r = R[p:p + 8]
    A = (r[4], r[2] | r[3] << 8); B = (r[7], r[5] | r[6] << 8)
    x0, y0 = (i % 4) * (2 * 8 * S + 30), (i // 4) * (8 * S + 34)
    srcs = [A] if r[0] & 0x80 else [A, B]          # bit 7 of the first byte set: no second source (the next descriptor's bytes follow)
    for k, (bk, ad) in enumerate(srcs): im.paste((tile if k == 0 else mask)(o(bk, ad)).resize((8 * S, 8 * S), Image.NEAREST), (x0 + k * (8 * S + 4), y0 + 22))
    d.text((x0, y0 + 2), 'size %d pattern %d: ' % (i // 4, i % 4) + ' / '.join('%02X:%04X' % x for x in srcs), fill=0)
    print('size %d pattern %d: first bytes %s, ' % (i // 4, i % 4, r[:2].hex()) + ', '.join('%s %02X:%04X' % (n, x[0], x[1]) for n, x in zip(('picture', 'second'), srcs)))
os.makedirs(os.path.dirname(a.out), exist_ok=True); im.save(a.out, optimize=True); print('->', a.out)
