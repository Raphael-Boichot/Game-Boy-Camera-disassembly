#!/usr/bin/env python3
"""The fifteen texts of the result / error screen, international and Japanese, side by side (docs §16.32; README highlights;
owner 2026-11-28: "use a red outline for the unused set").

  tools/jp/result_messages_sheet.py JP_ROM INTL_ROM [OUT.png]   (default roms/jp_rev_a/experiments/unused/result_messages_jp_vs_intl.png)

ResultScreen_MessageTbl (Japanese 09:739E, international 09:7407): 15 entries of 3 bytes (address low, high, bank); ResultScreen_LoadMessage
copies 40 tiles ($280 bytes) of entry $DBCF to $8900, shown as two rows of 20 tiles. Drawn from the ROM bytes, grey palette, at 2x;
international on the left. Entry $07 (no code asks for it; the international build blanked it) is framed in red in both columns.
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE))
J, U = open(sys.argv[1], 'rb').read(), open(sys.argv[2], 'rb').read()
OUT = sys.argv[3] if len(sys.argv) > 3 else os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'unused', 'result_messages_jp_vs_intl.png')
PAL = (255, 170, 85, 0); UNUSED = {0x07}
def fl(b, a): return a if b == 0 else b * 0x4000 + a - 0x4000
def strip(R, tbl, i):
    lo, hi, bank = R[fl(9, tbl) + 3 * i:fl(9, tbl) + 3 * i + 3]; o = fl(bank, hi << 8 | lo)
    im = Image.new('L', (160, 16))
    for t in range(40):
        for y in range(8):
            b0, b1 = R[o + 16 * t + 2 * y], R[o + 16 * t + 2 * y + 1]
            for x in range(8): im.putpixel((t % 20 * 8 + x, t // 20 * 8 + y), PAL[((b1 >> (7 - x)) & 1) << 1 | ((b0 >> (7 - x)) & 1)])
    return im.resize((320, 32), Image.NEAREST)
def fnt(sz, bold=False):
    q = '/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf' % ('-Bold' if bold else '')
    return ImageFont.truetype(q, sz) if os.path.exists(q) else ImageFont.load_default()
F, FB = fnt(16), fnt(18, True)
X = (60, 480); Y0, DY = 44, 48
im = Image.new('RGB', (820, Y0 + 15 * DY + 40), (255, 255, 255)); d = ImageDraw.Draw(im)
d.text((X[0], 10), 'International (09:7407)', fill=(0, 0, 0), font=FB); d.text((X[1], 10), 'Japanese (09:739E)', fill=(0, 0, 0), font=FB)
for i in range(15):
    y = Y0 + i * DY
    for c, (R, tbl) in enumerate(((U, 0x7407), (J, 0x739E))):
        d.text((X[c] - 52, y + 6), '%02X' % i, fill=(200, 0, 0) if i in UNUSED else (0, 0, 0), font=F)
        im.paste(strip(R, tbl, i).convert('RGB'), (X[c], y))
        if i in UNUSED: d.rectangle([X[c] - 5, y - 5, X[c] + 324, y + 36], outline=(220, 0, 0), width=4)
d.text((X[0], Y0 + 15 * DY + 8), 'Red: entry $07, which no code asks for (blanked in the international build).', fill=(200, 0, 0), font=F)
im.save(OUT, optimize=True); print(OUT, im.size)
