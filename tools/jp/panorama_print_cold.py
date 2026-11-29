#!/usr/bin/env python3
"""Can PANORAMA PRINT (mode $18) be opened before any 4-shot panorama sequence, and what does it read then? (2026-11-29, owner: "go as you
proposed"; docs §2 `$D7EE-$D7F1`).

  tools/jp/panorama_print_cold.py      (GBCAM_ROM = the Japanese ROM)

In the core, keys only, from power-on on a factory-calibrated synthetic save: A (main menu), then the guide path of node H33 (SHOOT > MAGIC >
PANORAMA, `A D D A D D A`, tools/jp/guide_nodes.py) and Down, A (the PRINT line of the panorama page). Prints the screens passed and the four
bytes wBurstPhotos ($D7EE-$D7F1) at each.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import lib; from lib import g
def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)
g.set_organic(1); g.reset(factory_sram()); g.run(500)
def show(t): print('%-6s %02X:%02X  wBurstPhotos = %s' % ((t,) + lib.cur() + (' '.join('%02X' % g.peek(0xD7EE + i) for i in range(4)),)))
show('boot')
for t in ['A'] + 'A D D A D D A'.split() + ['D', 'A']:
    lib.play(t, wait=60 if t in 'UDLR' else 150); show(t)
lib.play('w300'); show('w300')
