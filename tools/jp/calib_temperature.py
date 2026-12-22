#!/usr/bin/env python3
"""The calibration vector against the temperature, and what a vector made at another temperature costs (docs §18.13).

  tools/jp/calib_temperature.py JP.gb [--out sensor/calib_vectors_temperature.csv]

Input: the four saves sensor/calibration_saves/calibration_temp_*.sav (factory calibrations of one real camera in a freezer, outdoors, in a
room and on a radiator).
1. Vector: the twelve bytes of each save, their slope against the temperature (least squares, units per 10 degrees C) and the largest
   residual from that line.
2. Boot: each vector booted in the core with its sensor model, lens covered, for several dark currents (volts per second: 0.011 is the
   fit to camera 1, docs §19.12): the five offsets the boot searches end on (0xD5C6-0xD5CA). A vector made at another temperature costs
   what these offsets move by.
3. Factory calibration in the core from the blank save (sensor/calibration_saves/blank_AA_128KB.sav), in the dark, for a range of dark
   currents: the vector stored. It shows which bytes a dark current moves, to compare with the bytes the temperature moves.
Deterministic: the model's noise comes from the core's own generator.
"""
import argparse, csv, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
SAVES = [(-11.5, 'calibration_temp_minus11.5C.sav'), (7.0, 'calibration_temp_plus07.0C.sav'),
         (16.9, 'calibration_temp_plus16.9C.sav'), (37.2, 'calibration_temp_plus37.2C.sav')]
KD = (0.0, 0.0055, 0.011, 0.022, 0.044)
ap = argparse.ArgumentParser(); ap.add_argument('rom')
ap.add_argument('--out', default=os.path.join(REPO, 'sensor', 'calib_vectors_temperature.csv')); a = ap.parse_args()
G.load_rom(a.rom); T = np.array([t for t, _ in SAVES]); V = []; rows = []
for t, f in SAVES:
    sav = open(os.path.join(REPO, 'sensor', 'calibration_saves', f), 'rb').read(); v = list(sav[0x4FF2:0x4FFE]); V.append(v)
    rows.append(['vector', t, ''] + ['%02X' % x for x in v])
    for kd in KD:
        G.reset(sav); G.cam_model(True); G.cam_unit(1.0, kd, 0.002); G.cam_scene(0.0); G.run(300)
        rows.append(['boot', t, kd] + ['%02X' % G.peek(0xD5C6 + i) for i in range(5)] + [''] * 7)
        assert [int(x) for x in G.sram()[0x4FF2:0x4FFE]] == v          # the boot kept the vector: no factory calibration
blank = open(os.path.join(REPO, 'sensor', 'calibration_saves', 'blank_AA_128KB.sav'), 'rb').read()
for kd in (0.0, 0.0055, 0.007, 0.008, 0.009, 0.010, 0.011, 0.012, 0.013, 0.014, 0.0165, 0.022, 0.044):
    G.reset(blank); G.cam_model(True); G.cam_unit(1.0, kd, 0.002); G.cam_scene(0.0); G.run(1500)
    rows.append(['factory', '', kd] + ['%02X' % x for x in G.sram()[0x4FF2:0x4FFE]])
V = np.array(V, float); p = np.polyfit(T, V, 1); res = np.abs(V - (np.outer(T, p[0]) + p[1])).max(0)
rows.append(['slope_per_10C', '', ''] + ['%+.2f' % (10 * s) for s in p[0]]); rows.append(['max_residual', '', ''] + ['%.2f' % r for r in res])
with open(a.out, 'w', newline='') as fh:
    w = csv.writer(fh, lineterminator='\n'); w.writerow(['kind', 'temperature_C', 'dark_current_V_per_s'] + ['b%d' % i for i in range(12)]); w.writerows(rows)
print(open(a.out).read())
