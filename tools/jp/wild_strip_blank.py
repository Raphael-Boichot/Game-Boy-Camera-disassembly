#!/usr/bin/env python3
"""The blanking test of the wild frames 01 and 04 in BGB (docs §16.13): are the lateral strips of their sheets what the printer gets?

  tools/jp/wild_strip_blank.py ROM.gb OUTDIR

For each frame, the same print twice with the printer helper (bgb_print_options.py, a synthetic camera): from the ROM, and from a copy in which the 104 last
tiles of the sheet ($1180-$17FF: the 56 strip tiles and 48 blank ones) are overwritten with $FF. Counts the printed tiles that change, and where.
Writes wild_strip_blank.csv and wild_strip_blank.png (the four prints)."""
import csv, glob, os, subprocess, sys
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from wild_border_check import load, tile_at
rom, out = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2]); os.makedirs(out, exist_ok=True); R = open(rom, 'rb').read(); jobs = []; rows = []; pics = []
for i, k in enumerate((0, 3)):
    b = bytearray(R); o = 0xC4000 + k * 0x1800; b[o + 0x1180:o + 0x1800] = b'\xff' * 0x680; f = os.path.join(out, 'blank%d.gb' % k); open(f, 'wb').write(b)
    for j, (n, r) in enumerate((('rom', rom), ('blanked', f))):
        jobs.append(subprocess.Popen([sys.executable, os.path.join(HERE, 'bgb_print_options.py'), r, os.path.join(out, '%s%d' % (n, k)), '--jobs', 'wild%d' % k, '--port', str(8870 + 2 * i + j), '--tail', '3000'], stdout=subprocess.DEVNULL))
for p in jobs: p.wait()
STRIP = {(c, r) for c in (0, 1, 18, 19) for r in range(6, 20)}
for k in (0, 3):
    A, B = (load(os.path.join(out, '%s%d' % (n, k), 'wild%d' % k)) for n in ('rom', 'blanked')); assert A.size == B.size == (160, 240), (A.size, B.size); a, b = A.load(), B.load(); o = 0xC4000 + k * 0x1800
    ch = {(c, r) for r in range(30) for c in range(20) if tile_at(a, c, r) != tile_at(b, c, r)}; ex = sum(tile_at(a, c, r) == R[o + 16 * (280 + 4 * (r - 6) + (0, 1, 18, 19).index(c)):][:16] for c, r in STRIP)
    ff = sum(R[o + 16 * t:][:16] == b'\xff' * 16 for t in range(280, 336)); rows.append(['%02d' % (k + 1), '%02X:%04X' % (o >> 14, 0x4000 + (o + 0x1180) % 0x4000), ex, ff, len(ch), len(ch & STRIP), len(ch - STRIP)]); print(*rows[-1]); pics += [A, B]
with open(os.path.join(out, 'wild_strip_blank.csv'), 'w', newline='') as f: w = csv.writer(f, lineterminator='\n'); w.writerow('wild_frame,strip_address,strip_tiles_printed_exactly,strip_tiles_already_FF,printed_tiles_changed,of_them_in_the_strips,elsewhere'.split(',')); w.writerows(rows)
c = Image.new('L', (4 * 160 + 3 * 8, 240), 255)
for i, p in enumerate(pics): c.paste(p, (i * 168, 0))
c.save(os.path.join(out, 'wild_strip_blank.png'))
for k in (0, 3): os.remove(os.path.join(out, 'blank%d.gb' % k))
