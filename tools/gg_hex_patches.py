#!/usr/bin/env python3
"""Each Game Genie code of the README as a hex-editor patch: file offset, old byte, new byte (2026-11-30, owner: a Game Boy Camera cannot be
plugged into a Game Genie; give the patch for a flashable camera).

  tools/gg_hex_patches.py --jp JP.gb --us US.gb --gold GOLD.gb --kitty KITTY.gb

A code ABC-DEF-GHI (the 8th digit H is not used here): new value = AB, address = ((F xor $F) << 12) | CDE, old value = ((G << 4) | I)
rotated right by 2, xor $BA. For every ROM the code is meant for, the banks whose byte at that address equals the old value are listed (an
emulator's Game Genie patches all of them while mapped); the README gives the offset of the intended bank, BB x $4000 + address - $4000.
"""
import argparse
ap = argparse.ArgumentParser()
for t in ('jp', 'us', 'gold', 'kitty'): ap.add_argument('--' + t)
a = ap.parse_args()
CODES = [('453-B48-E6E', 'jp', 'title music in full (1/2)'), ('454-388-E6E', 'jp', 'title music in full (2/2)'), ('0FD-199-F76', 'jp', 'eight extra hot-spot effects'),
         ('00A-CEB-3AE', 'jp', 'receive by browsing'), ('00A-8BB-3AE', 'us gold', 'receive by browsing'), ('083-32A-FA6', 'us gold', 'the 8th wild frame'),
         ('183-63B-E6E', 'kitty', 'the Pompompurin picture')]
def dec(c):
    d = c.replace('-', ''); x = (int(d[6], 16) << 4) | int(d[8], 16)
    return int(d[0:2], 16), ((int(d[5], 16) ^ 0xF) << 12) | int(d[2:5], 16), (((x >> 2) | (x << 6)) & 0xFF) ^ 0xBA
for code, roms, what in CODES:
    new, ad, old = dec(code)
    for r in roms.split():
        if not getattr(a, r): continue
        R = open(getattr(a, r), 'rb').read()
        hits = [b for b in range(len(R) // 0x4000) if (b == 0 or ad >= 0x4000) and R[ad if ad < 0x4000 else b * 0x4000 + ad - 0x4000] == old] if ad >= 0x4000 else ([0] if R[ad] == old else [])
        print('%s %-5s %-30s address %04X: $%02X -> $%02X; banks holding $%02X there: %s' % (code, r, what, ad, old, new, old,
              ', '.join('%02X (offset 0x%05X)' % (b, ad if ad < 0x4000 else b * 0x4000 + ad - 0x4000) for b in hits) or 'none'))
