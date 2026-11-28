#!/usr/bin/env python3
"""The fast calibration sanity check with real values (owner 2026-11-28: "use the real CHECK values taken from the factory saves"): the
check screen of the Japanese ROM run in the project's core with its sensor model, lens covered (the check is made in the dark, owner
2026-11-23), from a factory-fresh save (docs §11: the tolerance bytes 1B 13 and the factory vector, as the camera left the factory).

  tools/jp/calib_screens_core.py JP.gb FACTORY.sav [OUTDIR]   (default roms/jp_rev_a/experiments/secret/)

  calib_sanity_check_ok_core.png   the factory save as it is: its tolerance bytes, its stored slots 10 / 11 (GAIN8, GAINA), the readings
                                   of the core's sensor model in the dark
  calib_sanity_check_ng_core.png   the same save with the vector of camera CE10245109's calibration in intense light written in (vector +
                                   checksum at $04FF2 and $11FF2, sensor/calibration_saves/, §18.13), the tolerance bytes kept: what a retail
                                   camera would show after a calibration made in strong light
Every button except B held through power-on (the core's key byte $DF = $FFA1 $FD), 2,500 frames, the background layer drawn from VRAM.
The saves are not in the repository (the factory saves are the owner's, kept private); only the four printed bytes of each come out here.
The new readings are the sensor model's (I: a model of the sensor, docs §19.12), the stored bytes and the verdict rule are the ROM's (C).
"""
import os, sys
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
ROM, FAC = sys.argv[1], sys.argv[2]; OUT = sys.argv[3] if len(sys.argv) > 3 else os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'secret')
PAL = (255, 170, 85, 0)
def bg():
    lcdc, bgp = G.peek(0xFF40), G.peek(0xFF47); m = 0x9C00 if lcdc & 8 else 0x9800; sig = not (lcdc & 0x10)
    im = Image.new('L', (160, 144))
    for py in range(144):
        for px in range(160):
            t = G.peek(m + (py // 8) * 32 + px // 8); a = (0x9000 + ((t ^ 0x80) - 0x80) * 16) if sig else 0x8000 + t * 16
            b0, b1 = G.peek(a + (py % 8) * 2), G.peek(a + (py % 8) * 2 + 1); c = ((b1 >> (7 - px % 8)) & 1) << 1 | ((b0 >> (7 - px % 8)) & 1)
            im.putpixel((px, py), PAL[(bgp >> (2 * c)) & 3])
    return im
def cks(v):
    s = x = 0
    for b in v: s = (s + b) & 0xFF; x ^= b
    return bytes([(s + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
fac = bytearray(open(FAC, 'rb').read()); ng = bytearray(fac)
VEC = bytes(open(os.path.join(REPO, 'sensor', 'calibration_saves', 'CE10245109_calibration_in_intense_light.sav'), 'rb').read()[0x4FF2:0x4FFE])
for o in (0x4FF2, 0x11FF2): ng[o:o + 14] = VEC + cks(VEC)
for name, sav in (('calib_sanity_check_ok_core', fac), ('calib_sanity_check_ng_core', ng)):
    G.load_rom(ROM); G.reset(bytes(sav)); G.cam_model(True); G.cam_unit(); G.cam_scene(0.0); G.keys(0xDF); G.run(2500)
    bg().save(os.path.join(OUT, name + '.png'))
    print('%s: tolerance %02X %02X, stored GAIN8 %02X GAINA %02X' % (name, sav[0x4FF0], sav[0x4FF1], sav[0x4FFC], sav[0x4FFD]))
