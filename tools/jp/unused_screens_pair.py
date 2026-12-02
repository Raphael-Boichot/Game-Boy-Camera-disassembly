#!/usr/bin/env python3
"""The unused full screens of the Japanese ROM beside the screen the game really shows (README, under the sheet of the never-reached
assets; docs 16.24; owner 2026-11-28: "present side by side the two stand-by screens, used and unused, then the unused DEBA GAME screen").

  tools/jp/unused_screens_pair.py JP_ROM [OUT.png]   (default roms/jp_rev_a/experiments/unidentified/unused_screens_pair.png)

1. The shipped stand-by screen of the image exchange (mode $0E), drawn from the ROM bytes as Mode0E_State06_ExchangeSetup copies them
   (15:6C00 -> $9000, 15:7400 -> $8800, map 24:5180 -> $9800, LCDC.4 = 0 addressing; docs §14.4, checked against BGB's VRAM by
   tools/jp/exchange_screens_check.py); the background layer only (no sprites), in the plain grey palette (the game shows it inverted).
2. The unused alternate stand-by screen: map 23:5CC0 through the tile set 14:4000-502F (23_5CC0_map_screen.png,
   tools/jp/map_23_5CC0_screen.py: a direct draw of the ROM bytes).
3. The unused one-page main menu with the "DEBA GAME" logo, map 25:7820 with the tiles 17:5500 (25_7820_map_screen.png: BGB,
   patched-ROM capture).
All 160 x 144 at 6x, grey palette; neither unused screen has a loader in either ROM. A red frame marks the unused screens.
Below the DEBA GAME menu (owner 2026-12-02): the translation of its Japanese boxes, with the name of the same item in the shipped
Japanese menu and in the international ROM (docs §16.2, §16.25.4); the English plates (BASIC MODE, VIEW MODE, EDIT MODE, STATUS) as drawn. Below the two stand-by screens: the translation of their text.
"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); A = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'roms', 'jp_rev_a', 'experiments', 'unidentified')
ROM = np.frombuffer(open(sys.argv[1], 'rb').read(), np.uint8)
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(A, 'unused_screens_pair.png')
def off(b, a): return b * 0x4000 + (a - 0x4000)
PAL = np.array([255, 170, 85, 0], np.uint8)
def shipped():
    v = np.zeros(0x2000, np.uint8)
    v[0x1000:0x1800] = ROM[off(0x15, 0x6C00):off(0x15, 0x6C00) + 0x800]; v[0x800:0xF00] = ROM[off(0x15, 0x7400):off(0x15, 0x7400) + 0x700]
    m = ROM[off(0x24, 0x5180):off(0x24, 0x5180) + 0x240]
    img = np.zeros((144, 160), np.uint8)
    for r in range(18):
        for c in range(20):
            i = int(m[r * 32 + c]); a = 0x1000 + 16 * i if i < 128 else 0x800 + 16 * (i - 128)
            for y in range(8):
                b0, b1 = int(v[a + 2 * y]), int(v[a + 2 * y + 1])
                for x in range(8): img[r * 8 + y, c * 8 + x] = PAL[((b1 >> (7 - x)) & 1) << 1 | ((b0 >> (7 - x)) & 1)]
    return Image.fromarray(img).resize((960, 864), Image.NEAREST)
P = [shipped(), Image.open(os.path.join(A, '23_5CC0_map_screen.png')).convert('L'), Image.open(os.path.join(A, '25_7820_map_screen.png')).convert('L')]
def fnt(sz, bold=True):
    for q in ('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf' % ('-Bold' if bold else ''), '/usr/share/fonts/dejavu/DejaVuSans%s.ttf' % ('-Bold' if bold else '')):
        if os.path.exists(q): return ImageFont.truetype(q, sz)
    return ImageFont.load_default(size=sz)
f0, f1, f2 = fnt(34), fnt(28), fnt(20, False)
M, GAP, BIG, TOP = 24, 28, 64, 170
CAP = [('Used: the stand-by screen the game shows', 'map 24:5180 + tiles 15:6C00 / 15:7400 (mode $0E), from the ROM bytes', 'background layer only; the game shows it inverted', False),
       ('Unused: the alternate stand-by screen', 'map 23:5CC0 + tiles 14:4000-502F, from the ROM bytes', 'no code loads the map or the tiles, in either ROM', True),
       ('Unused: the one-page main menu ("DEBA GAME")', 'map 25:7820 + tiles 17:5500-67FF; BGB, patched-ROM capture', 'no code loads the map or the tiles, in either ROM', True)]
xs = [M, M + 960 + GAP, M + 2 * 960 + GAP + BIG]
TR = [('通信', 'tsūshin', 'communication', 'つうしん', 'LINK'), ('どみる', 'domiru', 'a coined word (docs §16.2)', 'どみーる', 'SHOW'),
      ('撮る', 'toru', 'to shoot (a photo)', 'とる', 'SHOOT'), ('見る', 'miru', 'to look, to view', 'みる', 'VIEW'),
      ('遊ぶ', 'asobu', 'to play', 'あそぶ', 'PLAY'), ('らくがき', 'rakugaki', 'doodle, scribble', 'らくがき', 'DOODLE'),
      ('編集', 'henshū', 'editing', 'へんしゅう', 'EDIT')]
_JP = '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
fj = ImageFont.truetype(_JP, 26) if os.path.exists(_JP) else f2; fh = fnt(22); fr = fnt(22, False)
COLS = [0, 130, 280, 600, 790]; RH = 40; TT = TOP + 864 + 34
im = Image.new('RGB', (xs[2] + 960 + M, TT + 44 + RH * (len(TR) + 1) + M), (255, 255, 255)); d = ImageDraw.Draw(im)
d.text((xs[2], TT), 'The boxes of the DEBA GAME menu, translated', fill=(0, 0, 0), font=f1)
for k, h in enumerate(('box', 'reading', 'meaning', 'shipped JP', 'international')): d.text((xs[2] + COLS[k], TT + 44), h, fill=(70, 70, 70), font=fh)
d.text((xs[0], TT), 'The text of the two stand-by screens, translated', fill=(0, 0, 0), font=f1)
ST = [('アイデアがいっぱい', 'aidea ga ippai', '"full of ideas" (both screens)'), ('任天堂', 'Nintendō', 'Nintendo (the unused screen only)')]
SC = [0, 300, 560]
for k, h in enumerate(('text', 'reading', 'meaning')): d.text((xs[0] + SC[k], TT + 44), h, fill=(70, 70, 70), font=fh)
for j, row in enumerate(ST):
    for k, t in enumerate(row): d.text((xs[0] + SC[k], TT + 44 + RH * (j + 1) - (4 if k == 0 else 0)), t, fill=(0, 0, 0), font=fj if k == 0 else fr)
for j, row in enumerate(TR):
    y = TT + 44 + RH * (j + 1)
    for k, t in enumerate(row): d.text((xs[2] + COLS[k], y - (4 if k in (0, 3) else 0)), t, fill=(0, 0, 0), font=fj if k in (0, 3) else fr)
d.text((xs[0], 12), 'The image-exchange stand-by screen: used and unused', fill=(0, 0, 0), font=f0)
d.text((xs[2], 12), 'An unused main menu', fill=(0, 0, 0), font=f0)
d.line([(xs[2] - BIG // 2, 12), (xs[2] - BIG // 2, TOP + 864)], fill=(160, 160, 160), width=3)
for x, pic, (t1, t2, t3, unused) in zip(xs, P, CAP):
    d.text((x, 62), t1, fill=(200, 0, 0) if unused else (0, 0, 0), font=f1); d.text((x, 102), t2, fill=(70, 70, 70), font=f2); d.text((x, 130), t3, fill=(70, 70, 70), font=f2)
    im.paste(pic.convert('RGB'), (x, TOP))
    d.rectangle([x - 4, TOP - 4, x + pic.width + 3, TOP + pic.height + 3], outline=(220, 0, 0) if unused else (0, 0, 0), width=5 if unused else 2)
im.save(OUT, optimize=True); print(OUT, im.size)
