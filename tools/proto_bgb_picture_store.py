#!/usr/bin/env python3
"""Where the prototype keeps the pictures its MOVIE TEST saves, in BGB (ROADMAP item 17, 2026-11-29: the $B000-$BFFF area, "picture store
(?)", confirmed in BGB; prototype L4).

  tools/proto_bgb_picture_store.py PROTO_BGB.gb OUT_DIR [--n 5] [--report roms/prototype_debagame/sram/picture_store_bgb_proto.csv]

The code (C, read in bank $00): PICT_SAVE_GO (00:1CA6) copies $1000 bytes from WRAM $D000 to $A000, or to $B000 when the picture number
wPICT_NUM ($C0CC) is odd, in RAM bank wPICT_NUM / 2 + 1 (`ld a,[$C0CC] ; srl a ; jr nc ; ld de,$B000 ; add 1 ; ld [$4000],a`), the
write enable $0A at $0000 around the copy; MAKE_GALLERY (00:1D61) reads them back the same way (picture wPICT_NUM - 1, wrapping from 0
to 29). So the 30 pictures fill banks 1-15, two a bank, and bank 0 is the sensor's buffer only.
The run (BGB, the header-patched copy, from 128 KiB of $00; keys in the format of tools/jp/bgb_run.py): the menu, MOVIE TEST (Down x 3,
A), then N times: A held 70 frames (the movie loop reads the keys once per capture), the save screen, A held 70 frames (Yes). The end
SRAM is read per bank half: the halves that are no longer all $00 (bank 0 $A000 is the sensor's buffer), and wPICT_NUM, the number
of pictures saved; they land where the formula says if the other halves written are, in order, bank 1 $A000, bank 1 $B000, bank 2 $A000 ...
"""
import argparse, csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, 'jp'))
import bgb_run as B
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('out'); ap.add_argument('--n', type=int, default=5)
ap.add_argument('--report', default=os.path.join(os.path.dirname(HERE), 'roms', 'prototype_debagame', 'sram', 'picture_store_bgb_proto.csv')); a = ap.parse_args()
os.makedirs(a.out, exist_ok=True); blank = os.path.join(a.out, 'blank.sav'); open(blank, 'wb').write(bytes(0x20000))
MOVIE = [('A', 4, 90), ('Down', 4, 20), ('Down', 4, 20), ('Down', 4, 20), ('A', 4, 300)]
seq = MOVIE + [('A', 70, 60), ('A', 70, 300)] * a.n
r = B.run(a.rom, blank, os.path.join(a.out, 'store'), seq, free=200); st = r['st']; sr, wr = st['SRAM'], st['WRAM']
halves = []
for b in range(16):
    for h, base in ((0, 0xA000), (1, 0xB000)):
        part = sr[b * 0x2000 + h * 0x1000:b * 0x2000 + (h + 1) * 0x1000]
        if any(part): halves.append((b, base, sum(1 for x in part if x)))
expect = [(n // 2 + 1, 0xB000 if n & 1 else 0xA000) for n in range(wr[0xCC])]      # the pictures saved (a press can fall between two captures)
got = [(b, base) for b, base, _ in halves if b != 0]
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['ram_bank', 'cpu_addr', 'nonzero_bytes', 'picture_by_the_formula'])
    for b, base, nz in halves:
        k = expect.index((b, base)) if (b, base) in expect else ''
        w.writerow(['%02X' % b, '%04X' % base, nz, k])
print('proto_bgb_picture_store: GAME_SEQ %02X, wPICT_NUM %d; halves written %s; the formula gives %s: %s'
      % (wr[0xA0], wr[0xCC], ' '.join('%X:%04X' % (b, base) for b, base, _ in halves), ' '.join('%X:%04X' % x for x in expect),
         'the same' if got == expect else 'DIFFERENT'))
