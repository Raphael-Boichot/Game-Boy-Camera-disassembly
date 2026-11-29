#!/usr/bin/env python3
"""A real album Copy in the core, for the copy-badge test of the editor save-back (2026-11-29, owner: "go as you proposed"; docs §16.19).

  tools/jp/editor_copy_real.py NO_PHOTO_UNLOCKED_SAVE FULL_UNLOCKED_SAVE OUT.sav      (GBCAM_ROM = the Japanese ROM)
  then: tools/jp/editor_copy_flag.py OUTDIR --sav OUT.sav --starts 10:09

Step 1 (keys only, no poke): on the unlocked save without photos (synthetic unl_CE10063189), the key path of tools/jp/bgb_albumb_copy_stage1.py
(B held at power-on, then EDIT > ALBUM > COPY of the stock pictures B01-B08 into the A album) is run in the core; the copy flag F33 (byte
$33 of both tag copies of each slot, slot n at SRAM $2000 + n x $1000, copies at +$F00 and +$F5C) is read in the 8 slots written.
Step 2: slots 0-7 of the full unlocking save (unl_CE10238211, the save the corpus entries were recorded with) are replaced by the 8 copied
slots, whole (photo, thumbnail, both tag copies with their checksums as the game wrote them), so the corpus paths into the editor
(editor_copy_flag.py) edit a photo that the game itself copied.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
if len(sys.argv) != 4: sys.exit(__doc__)
import lib; from lib import g
import guide_nodes as G
KEY = dict(A=g.A, B=g.B, L=g.LEFT, R=g.RIGHT, U=g.UP, D=g.DOWN, s=g.SELECT, S=g.START)
g.set_organic(1); g.reset(open(sys.argv[1], 'rb').read()); g.keys(g.B); g.run(250); g.keys(0); g.run(150)
P1 = 'A R A D L L A R A R A D L L A R A R A'          # page of 8 cells, as in bgb_albumb_copy_stage1.py
for t in ['A'] + G.tokens('D s D A A A' + ' R' * 9 + ' ' + P1 + ' R', 'L'):
    g.keys(KEY[t]); g.run(4); g.keys(0); g.run(60 if t in 'LRUD' else 150)
s = bytes(g.sram()); print('copy: end %02X:%02X, photos %d' % (lib.cur() + (g.peek(0xD561),)))
for n in range(8): print('  slot %d: F33 = %d / %d (tag copies)' % (n, s[0x2000 + n * 0x1000 + 0xF33], s[0x2000 + n * 0x1000 + 0xF5C + 0x33]))
u = bytearray(open(sys.argv[2], 'rb').read())
for n in range(8): u[0x2000 + n * 0x1000:0x3000 + n * 0x1000] = s[0x2000 + n * 0x1000:0x3000 + n * 0x1000]
open(sys.argv[3], 'wb').write(u); print('grafted save ->', sys.argv[3])
