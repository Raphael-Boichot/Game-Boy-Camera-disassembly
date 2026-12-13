#!/usr/bin/env python3
"""Stamp the PHYSICAL slot number into every photo and thumbnail of a save, so that a screenshot tells which slot the game reads.

  numbered_save.py IN.sav OUT.sav

Photo (000-DFF, 128x112, 16x14 tiles) gets "S07" etc. in big black digits on white, with a grey band whose height is the slot number
(easy to read on a thumbnail-sized grab too); the thumbnail (E00-EFF, 32x32, 4x4 tiles) gets the number alone. Tags, vector and
checksums are not touched: the image bytes are outside every protected block (the image checksum F34-F35 is never verified, sram map §3.3).
"""
import sys
from PIL import Image, ImageDraw


def enc(img):                       # PIL 'L' image with values 0..3 (3 = black) -> 2bpp tiles, row-major
    w, h = img.size; px = img.load(); out = bytearray()
    for ty in range(h // 8):
        for tx in range(w // 8):
            for y in range(8):
                lo = hi = 0
                for x in range(8):
                    p = px[tx * 8 + x, ty * 8 + y]
                    lo |= (p & 1) << (7 - x); hi |= (p >> 1 & 1) << (7 - x)
                out += bytes((lo, hi))
    return bytes(out)


def stamp(text, w, h, scale, band=None):
    small = Image.new('L', (w // scale, h // scale), 0); d = ImageDraw.Draw(small)
    l, t, r, bt = d.textbbox((0, 0), text)
    d.text(((small.width - (r - l)) // 2 - l, (small.height - (bt - t)) // 2 - t), text, fill=3)
    img = small.resize((w, h), Image.NEAREST)
    if band:
        ImageDraw.Draw(img).rectangle((0, h - band, w - 1, h - 1), fill=1)
        ImageDraw.Draw(img).rectangle((0, 0, 3 * band, 3), fill=2)
    return img


if __name__ == '__main__':
    b = bytearray(open(sys.argv[1], 'rb').read())
    for n in range(1, 31):
        base = 0x2000 + (n - 1) * 0x1000
        b[base:base + 0xE00] = enc(stamp('S%02d' % n, 128, 112, 4, band=n))
        b[base + 0xE00:base + 0xF00] = enc(stamp('%d' % n, 32, 32, 2))
    open(sys.argv[2], 'wb').write(bytes(b))
