#!/usr/bin/env python3
"""The unused assets of the prototype ("DEBAGAME"), one sheet in the style of the Japanese one (2026-11-12):
roms/prototype_debagame/assets/unused_sheet_proto.png.

  tools/proto_unused_sheet.py PROTO.gb [--check]

Two parts, as the categories of assets/unused_proto.csv (tools/unused_table.py):
  documented by TCRF (https://tcrf.net/Proto:Game_Boy_Camera, Unused Graphics): the fourteen pictures (photo 4 is photo 5 with the
    palette inverted, as TCRF shows it; photo 6 with its two top rows from bank $23), the NEO title logo (its map drawn with its
    tiles), the editor UI (the map BG_F_SCR drawn with the editor tiles at ids $80-$FF and the settings font CONF2 below), the
    arrow cursor;
  not documented by TCRF: the edited rows of photo 8 (bank $1D) and of photo 10 (bank $1C), the PROGRAM tiles, the settings-font
    glyph of bank $3A (反転 where bank $03 has パレット), the edited glyphs of the font copies (02:6EA1, 02:6F93 against FNTOOE1).
Every picture is drawn from the ROM bytes (white / light grey / dark grey / black), x2, with its address, size and label; one row per category
(owner 2026-12-02), in the order photos 1-5, photos 6-10, drawings, interface; edited rows, tiles and glyphs.
"""
import argparse, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import asset_sheet as A_
from asset_sheet import tiles, side
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(os.path.dirname(HERE), 'roms', 'prototype_debagame', 'assets', 'unused_sheet_proto.png')
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--check', action='store_true'); a = ap.parse_args()
R = open(a.rom, 'rb').read()
def fl(b, ad): return b * 0x4000 + ad - 0x4000
def g(b, ad, n): return R[fl(b, ad):fl(b, ad) + n]
def tmap(mp, cols, rows, src, show=(20, 18)):
    im = A_.Image.new('L', (show[0] * 8, show[1] * 8), 255)
    for r in range(show[1]):
        for c in range(show[0]):
            o = src(mp[r * cols + c])
            if o is not None: im.paste(A_.tile(R[o:o + 16]), (c * 8, r * 8))
    return im
from PIL import Image
PHOTO = 3584
P10 = g(0x05, 0x6A01, PHOTO); s1c = g(0x1C, 0x4001, 512); p10 = bytearray(19 * 14 * 16)   # photo 10 on a canvas 3 tiles wider
for r in range(14):
    for c in range(16): o = (r * 19 + c) * 16; p10[o:o + 16] = P10[(r * 16 + c) * 16:(r * 16 + c + 1) * 16]
for r in range(2):                    # the $1C strip sits 3 tiles left of its place: its tile c is column c + 3 (its last 3, the mark, right of the photo)
    for c in range(16): o = ((6 + r) * 19 + c + 3) * 16; p10[o:o + 16] = s1c[(r * 16 + c) * 16:(r * 16 + c + 1) * 16]
p10v = bytes(p10)
p6 = g(0x23, 0x60E1, 512) + g(0x30, 0x4201, 3072); p8 = g(0x05, 0x4E01, PHOTO)
pics = [('photo 1', '30:4E01', tiles(g(0x30, 0x4E01, PHOTO))), ('photo 2', '30:5C01', tiles(g(0x30, 0x5C01, PHOTO))), ('photo 3', '30:6A01', tiles(g(0x30, 0x6A01, PHOTO))),
        ('photo 4 = photo 5 inverted', '01:5C81', tiles(g(0x01, 0x5C81, PHOTO), inv=True)), ('photo 5 SIMO', '01:5C81', tiles(g(0x01, 0x5C81, PHOTO))),
        ('photo 6 (rows 0-1: 23:60E1)', '30:4201', tiles(p6)), ('photo 7 HOI_U', '05:4001', tiles(g(0x05, 0x4001, PHOTO))), ('photo 8 HOI_D', '05:4E01', tiles(p8)),
        ('photo 9 HOI_L', '05:5C01', tiles(g(0x05, 0x5C01, PHOTO))), ('photo 10 HOI_R', '05:6A01', tiles(g(0x05, 0x6A01, PHOTO))),
        ('drawing 1 FACE5', '06:4001', tiles(g(0x06, 0x4001, PHOTO))), ('drawing 2 FACE6', '06:4E01', tiles(g(0x06, 0x4E01, PHOTO))),
        ('drawing 3 FACE7', '06:5C01', tiles(g(0x06, 0x5C01, PHOTO))), ('drawing 4 FACE8', '06:6A01', tiles(g(0x06, 0x6A01, PHOTO)))]
neo = tmap(g(0x38, 0x5801, 576), 32, 18, lambda i: fl(0x38, 0x5001) + i * 16 if i < 96 else None)
edit = tmap(g(0x03, 0x7481, 576), 32, 18, lambda i: fl(0x02, 0x7581) + (i - 0x80) * 16 if i >= 0x80 else fl(0x03, 0x5A41) + i * 16)
def crop(im):                          # a map drawn on a whole screen: its blank (white) margins cropped, on tile bounds
    bb = A_.Image.eval(im, lambda v: 255 - v).getbbox(); x0, y0 = bb[0] // 8 * 8, bb[1] // 8 * 8
    return im.crop((x0, y0, -(-bb[2] // 8) * 8, -(-bb[3] // 8) * 8))
neo, edit = crop(neo), crop(edit)
cur = tiles(g(0x02, 0x42E1, 32) + g(0x02, 0x43E1, 32), w=2)
tcrf = [('NEO title logo (white margins cropped)', 'map 38:5801, tiles 38:5001', neo), ('editor UI: map BG_F_SCR (white margins cropped)', '03:7481 + tiles 02:7581', edit), ('arrow cursor', '02:42E1 + 02:43E1', cur.resize((64, 64), Image.NEAREST))]
glyph = lambda b: tiles(g(b, 0x6701, 64) + g(b, 0x6801, 64), w=4)
own = [('photo 8 rows 2-3, edited', '1D:4001 (left) / 05:5001', side(tiles(p8[:512] + g(0x1D, 0x4001, 512) + p8[1024:]), tiles(p8))),
       ('photo 10 rows 6-7, edited', '1C:4001 (left) / 05:7001', side(tiles(p10v, w=19), tiles(P10))),
       ('PROGRAM, 4 drawn tiles of 128', '02:6581', tiles(g(0x02, 0x6581, 64), w=4).resize((64, 16), Image.NEAREST)),
       ('settings glyph: 反転 (3A) / パレット (03)', '3A:6701 / 03:6701', side(glyph(0x3A).resize((64, 32), Image.NEAREST), glyph(0x03).resize((64, 32), Image.NEAREST))),
       ('font copy, edited glyphs (02) / FNTOOE1 (01)', '02:6E81 / 01:4901', side(tiles(g(0x02, 0x6E81, 0x280)), tiles(g(0x01, 0x4901, 0x280))))]
grp = lambda names, src: [it for n in names for it in src if it[0] == n]
P_ = [x[0] for x in pics]
tcrf_groups = [('Photos 1-5: whole frames', grp(P_[0:5], pics)), ('Photos 6-10: cut-out heads (photo 6, then HOI up / down / left / right)', grp(P_[5:10], pics)),
               ('Drawings 1-4: FACE5-8 (frames 4-7 of the retail View menu animation)', grp(P_[10:14], pics)), ('Interface: the NEO title logo, the editor UI, the arrow cursor', tcrf)]
own_groups = [('Edited rows of photos 10 and 8 (left: with the edited rows; right: the photo as stored)', own[1:2] + own[0:1]), ('Tiles and glyphs', own[2:])]
sys.exit(A_.sheet('Unused assets, Pocket Camera Prototype (Japan) ("DEBAGAME")',
                  'Drawn from the ROM bytes, x2 (white / light grey / dark grey / black, 16 tiles per row as the camera stores them). Categories: roms/prototype_debagame/assets/unused_proto.csv (tools/unused_table.py).',
                  [('Documented by TCRF (https://tcrf.net/Proto:Game_Boy_Camera, Unused Graphics): the fourteen pictures, the NEO logo, the editor UI, the arrow cursor', A_.TCRF_COL, tcrf_groups),
                   ('Not documented by TCRF (found by this project)', A_.OWN_COL, own_groups)], OUT, a.check, 'proto_unused_sheet'))
