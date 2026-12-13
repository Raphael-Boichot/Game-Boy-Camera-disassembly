#!/usr/bin/env python3
"""Two live-input changes of the international build, checked in BGB on both ROMs (docs §16.38, 2026-12-13).

  tools/jp/bgb_intl_input_changes.py JP.gb US.gb [--out roms/jp_rev_a/experiments/intl_compare]

1. The animation player's music choice (mode $13 state 1): the key path of the screen catalogue (roms/*/screens/explore.csv,
   Japanese "A Left A Right A Down A", international "A Right A Right A Down A"), then Up, Down, Select one by one;
   reads wPlayerMusic ($D7BE) after each.
2. BRIGHTNESS during a panorama: SHUTTERBUG > PANORAMA > A (live view, variant $14), Up and Left, the shot (A), the save
   question answered A (back to the live view with wBurstCount = 1), then Up, Up, Left, Left; reads the variant ($D7E3),
   wBurstCount ($D7ED), the BRIGHTNESS setpoint ($D59A) and the CONTRAST row ($D59B) after each step.
Keys are held 4 frames and followed by 94 free frames (the pacing of the screen catalogue); no save (blank SRAM).
Writes input_changes_bgb.csv (rom, test, keys after the path, mode, state, the bytes) and music_screens_bgb.png (the two
music screens). The addresses are the same in both builds.
"""
import csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import bgb_run
from PIL import Image
a = sys.argv; jp, us = a[1], a[2]
out = a[a.index('--out') + 1] if '--out' in a else os.path.join(HERE, '..', '..', 'roms', 'jp_rev_a', 'experiments', 'intl_compare')
os.makedirs(out, exist_ok=True); tmp = os.path.join(out, '_bgb_tmp')
B = dict(music=0x17BE, variant=0x17E3, burst=0x17ED, setpoint=0x159A, contrast=0x159B)
TESTS = [('music', {'jp': 'A Left A Right A Down A', 'us': 'A Right A Right A Down A'}, 'Up Down Select'),
         ('panorama', {'jp': 'A A Down Down A Down Down A A', 'us': 'A A Down Down A Down Down A A'}, 'Up Left A A Up Up Left Left')]
rows, shots = [], {}
for tag, rom in (('jp', jp), ('us', us)):
    for test, path, extra in TESTS:
        ex = extra.split()
        for n in range(len(ex) + 1):
            r = bgb_run.run(rom, None, os.path.join(tmp, '%s_%s_%d' % (tag, test, n)), [(k, 4, 94) for k in path[tag].split() + ex[:n]])
            w = r['st'].get('WRAM', b'')
            rows.append(dict(rom=tag, test=test, keys=' '.join(ex[:n]) or '(path)', mode='%02X' % r['mode'], state='%02X' % r['state'],
                             **{k: '%02X' % w[v] for k, v in B.items()}))
            print(rows[-1], flush=True)
            if test == 'music' and n == len(ex) and os.path.exists(r['shot']): shots[tag] = Image.open(r['shot']).convert('RGB')
with open(os.path.join(out, 'input_changes_bgb.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, list(rows[0])); w.writeheader(); w.writerows(rows)
if len(shots) == 2:
    s = Image.new('RGB', (2 * 160 + 8, 144), 'white'); s.paste(shots['jp'], (0, 0)); s.paste(shots['us'], (168, 0))
    s.resize((s.width * 2, s.height * 2), Image.NEAREST).save(os.path.join(out, 'music_screens_bgb.png'))
import shutil; shutil.rmtree(tmp, ignore_errors=True)
