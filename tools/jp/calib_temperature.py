#!/usr/bin/env python3
"""The factory calibration vector against the temperature (docs §18.13, §19.5).

  tools/jp/calib_temperature.py [--out sensor/calib_vectors_temperature.csv]

Input: the four saves sensor/calibration_saves/calibration_temp_*.sav (factory calibrations of one real camera in a freezer, outdoors, in a
room and on a radiator). Writes the twelve bytes of each save, then for each byte the spread (largest minus smallest) and the slope
(least squares, units per 10 degrees C)."""
import argparse, csv, os
import numpy as np
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SAVES = [(-11.5, 'freezer', 'calibration_temp_minus11.5C.sav'), (7.0, 'outdoors', 'calibration_temp_plus07.0C.sav'),
         (16.9, 'room', 'calibration_temp_plus16.9C.sav'), (37.2, 'radiator', 'calibration_temp_plus37.2C.sav')]
ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument('--out', default=os.path.join(REPO, 'sensor', 'calib_vectors_temperature.csv')); a = ap.parse_args()
V = np.array([list(open(os.path.join(REPO, 'sensor', 'calibration_saves', f), 'rb').read()[0x4FF2:0x4FFE]) for _, _, f in SAVES])
slope = np.polyfit([t for t, _, _ in SAVES], V.astype(float), 1)[0]
rows = [['vector', t, p] + ['%02X' % x for x in v] for (t, p, _), v in zip(SAVES, V)]
rows += [['spread', '', ''] + list(V.max(0) - V.min(0)), ['slope_per_10C', '', ''] + ['%+.2f' % (10 * s) for s in slope]]
with open(a.out, 'w', newline='') as fh:
    w = csv.writer(fh, lineterminator='\n'); w.writerow(['kind', 'temperature_C', 'place'] + ['b%d' % i for i in range(12)]); w.writerows(rows)
print(open(a.out).read())
