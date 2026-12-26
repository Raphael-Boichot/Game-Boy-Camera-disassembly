#!/usr/bin/env python3
"""The saves of tools/jp/bgb_boot_fuzz.py booted in the project's core with the sensor model (docs §19.12), because BGB's sensor picture is fake:
does the boot measurement end on a real light, whatever calibration vector the save holds?

usage: core_boot_fuzz.py ROM BASE.sav OUT.csv [--n 100] [--seed 1] [--frames 3600] [--only calibration,noise_signed,mixed] [--part K/N]
One row per (family, index, light): the frame at which the title screen waits for a key (mode 19 state 3), empty if it does not within --frames
(59.73 a second); 'factory' when the boot is in the factory calibration (docs §8). Lights: scene illuminance in lux, LED light; 0 = lens covered."""
import sys, os, csv, argparse
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(HERE)), 'coverage', 'src'))
import gbcov as g
import bgb_boot_fuzz as F
LIGHTS = [0, 30, 300, 10000]
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--n', type=int, default=100)
ap.add_argument('--seed', type=int, default=1); ap.add_argument('--frames', type=int, default=3600); ap.add_argument('--only', default='calibration,noise_signed,mixed'); ap.add_argument('--part', default='0/1')
a = ap.parse_args(); g.load_rom(a.rom); g.cam_model(True); base = open(a.base, 'rb').read(); k, m = map(int, a.part.split('/')); bad = tot = 0
w = csv.writer(open(a.out, 'w', newline=''), lineterminator='\n'); w.writerow(['family', 'index', 'seed', 'note', 'lux', 'title_frame', 'result'])
for fam in a.only.split(','):
    for i in range(k, a.n, m):
        sav, note = F.build(base, fam, i, a.seed)
        for lux in LIGHTS:
            g.reset(sav); g.keys(0); g.cam_light(lux); t = ''
            for f in range(0, a.frames, 10):
                g.run(10)
                if g.peek(0xD5CE) == 0x19 and g.peek(0xD5CF) == 3: t = f + 10; break
            blank = F.CAL and all(set(sav[o:o + 12]) == {0xAA} for o in F.CAL)
            r = 'title' if t else 'factory' if blank else 'FAILED'; tot += 1; bad += not t; w.writerow([fam, i, a.seed, note, lux, t, r])
print(tot, 'boots', bad, 'without the title')
