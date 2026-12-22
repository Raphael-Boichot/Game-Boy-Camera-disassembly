#!/usr/bin/env python3
"""The five code pieces of the live view that BGB cannot run (docs §17.7), run in the project's core with its sensor model.

  tools/jp/sensor_set0_run.py JP.gb [--check]

They belong to register set 0, the set for very bright scenes, which the live view enters and leaves only when the light changes. BGB's
sensor always returns the same picture; the core's sensor model (docs §19.12) takes a light in lux. A synthetic camera (link_host.new_camera:
no real photo) is brought to the live view with keys, then the light alone is changed, step by step, in one run. No RAM is poked.
Writes roms/jp_rev_a/experiments/bgb_retrace/set0_light.csv, one row per light step: the light, the number of captures, the pieces
executed, each change of register set with the exposure C written at that change, and reg 1 and C of the last capture. Prints the same
changes in the two real-camera recordings that hold them, for comparison.
"""
import argparse, csv, io, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE)); sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, 'coverage', 'src'))
for v in ('GBCAM_CAPTURE_TIME', 'GBCAM_SENSOR'): os.environ.pop(v, None)      # the sensor model with the measured capture time, whatever the caller set
import gbcov as G
from link_host import new_camera
OUT = os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'bgb_retrace', 'set0_light.csv')
HEADS = (0x40A2, 0x40A9, 0x40B2, 0x40BA, 0x4138)
STEPS = [('room', 300, 'led', 0.18, 900), ('grey object in direct sun', 100000, 'daylight', 0.18, 900), ('window', 1000, 'daylight', 0.18, 900),
         ('white object in direct sun', 100000, 'daylight', 0.9, 900), ('room', 300, 'led', 0.18, 900)]      # light, lux, source, reflectance of the scene, frames
HEADER = ['step', 'light', 'scene_lux', 'reflectance', 'captures', 'pieces_executed', 'set_changes', 'last_reg1', 'last_C']
def changes(log):                                    # (reg 1, C) of each capture -> the changes between sets 0 (H-edge) and 1 (2-D edge)
    s = [(0 if r & 0xE0 == 0x20 else 1 if r & 0xE0 == 0xE0 and r & 0x1F < 4 else None, c) for r, c in log]
    return ['%d->%d at $%04X' % (p[0], q[0], q[1]) for p, q in zip(s, s[1:]) if {p[0], q[0]} == {0, 1}]
def recording(name):
    with open(os.path.join(REPO, 'sensor', 'more_recordings', name), encoding='utf-8') as f:
        return changes([(int(r['reg1'], 16), int(r['C'], 16)) for r in csv.DictReader(f)])

ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--check', action='store_true'); a = ap.parse_args()
new_camera(a.rom, '/tmp/set0_cam.sav', 1); save = open('/tmp/set0_cam.sav', 'rb').read()
G.load_rom(a.rom); G.set_organic(1); G.reset(save); G.cam_model(True); G.cam_unit(); G.cam_light(300, 'led'); G.L.gb_attach_printer(0); G.keys(0)
for frames, key in [(500, G.A), (200, G.A), (200, G.A), (300, 0)]: G.run(frames); G.keys(key); G.run(4); G.keys(0)
rows, prev = [], []
for i, (name, lux, light, refl, frames) in enumerate(STEPS, 1):
    G.cam_scene(float(G.face_lux(lux, reflectance=refl, light=light))); G.L.gb_cov_clear(); G.cam_log_clear(); G.run(frames)
    ex = G.cov_exec(); log = [(l[0], l[3] << 8 | l[4]) for l in G.cam_log()]
    hit = [h for h in HEADS if ex[0x0A * 0x4000 + h - 0x4000] == 1]
    rows.append([i, name, lux, refl, len(log), ' '.join('0A:%04X' % h for h in hit), '; '.join(changes(prev + log)), '%02X' % log[-1][0], '%04X' % log[-1][1]]); prev = log[-1:]
f = io.StringIO(); w = csv.writer(f, lineterminator='\n'); w.writerow(HEADER); w.writerows(rows)
for r in rows: print(*r, sep=' | ')
print('pieces executed: %d of %d' % (len({h for r in rows for h in r[5].split()}), len(HEADS)))
for n in ('cam2_Normal_use.csv', 'cam2_Violent_exposure_change.csv'): print(n, recording(n))
if a.check:
    if open(OUT, encoding='utf-8', newline='').read() != f.getvalue(): sys.exit('set0_light.csv is stale: rerun tools/jp/sensor_set0_run.py')
else: open(OUT, 'w', encoding='utf-8', newline='').write(f.getvalue())
