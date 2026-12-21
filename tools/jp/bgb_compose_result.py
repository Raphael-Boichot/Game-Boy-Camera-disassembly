#!/usr/bin/env python3
"""COMPOSE walked to its result screens by keys, in BGB: SPLIT (mode $17 state $09) and FUSION (state $0F), then A = keep the new photo (docs §16.19).

  tools/jp/bgb_compose_result.py ROM.gb OUTDIR

The camera is a new one with three photos, made in the core (link_host.new_camera), so its album has room. The unmodified ROM, no memory written.
Writes compose_result.csv (what the core and BGB hold at the end) and a BGB picture of each result screen."""
import csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.dirname(HERE)]
rom, out = os.path.abspath(sys.argv[1]), sys.argv[2]; os.environ['GBCAM_ROM'] = rom; os.makedirs(out, exist_ok=True)
import bgb_run, lib; from lib import g
from link_host import new_camera
MENU = [('A', 4, 300), ('Select', 4, 150), ('Right', 4, 150), ('A', 4, 250), ('Down', 4, 150), ('A', 4, 250)]           # title, lower page, SPECIAL, COMPOSE
PATH = {'SPLIT': [('Left', 4, 150), ('A', 4, 150), ('Down', 4, 150), ('Down', 4, 150), ('A', 4, 300)], 'FUSION': [('Right', 4, 150), ('A', 4, 150), ('Down', 4, 150), ('A', 4, 300)]}
sav = os.path.join(out, 'camera.sav'); new_camera(rom, sav, 3); S = open(sav, 'rb').read(); rows = []; os.environ['BGB_WP'] = 'D561//w/COUNT %a%'
for name, seq in PATH.items():
    for step, more in (('result', []), ('kept', [('A', 4, 400)])):
        demo, end, _ = bgb_run.core_demo(MENU + seq + more, S, free=250); core = (*end, g.peek(0xD561)); r = bgb_run.run(rom, sav, os.path.join(out, name + '_' + step), [], demo=demo); w = r['st']['WRAM']
        b = (r['mode'], r['state'], w[0x1561]); rows.append([name, step, '%02X:%02X' % core[:2], core[2], '%02X:%02X' % b[:2], b[2], 'yes' if core == b else 'NO']); print(*rows[-1])
        for x in ('.dem', '.sna', '.sav'): os.remove(os.path.join(out, name + '_' + step + x))
os.remove(sav)
with open(os.path.join(out, 'compose_result.csv'), 'w', newline='') as f: w = csv.writer(f, lineterminator='\n'); w.writerow('layout,step,core_state,core_photos,bgb_state,bgb_photos,same'.split(',')); w.writerows(rows)
