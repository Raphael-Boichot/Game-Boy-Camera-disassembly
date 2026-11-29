#!/usr/bin/env python3
"""The sensor-dependent code of a ROM run with the sensor model at every light of one ladder (ROADMAP item 14, 2026-11-29; owner: "boot,
calibration, sanity check, auto-exposure. Do not forget anything").

  tools/sensor_model_scenarios.py TAG ROM SAVEDIR [--out-dir roms/<folder>/trace]
  TAG = jp | us | gold | kitty | proto;  SAVEDIR = the synthetic saves of tools/make_synthetic_seed_saves.py

The same scenarios for every ROM, each at the seven lights of the ladder (the scene's illuminance through gbcov.face_lux: lens covered,
a dim room 30 lx LED, a room 300 lx LED, 300 lx incandescent, a window 1,000 lx, overcast 10,000 lx, direct sun 100,000 lx):
  boot        power-on from each save of the boot set, 600 frames: the gain probe, the O-register searches, the vector checks
  live        power-on, the ROM's own key path to the live view, 900 frames: the auto-exposure settling at that light
  steps       one run in the live view through the ladder up then down, 450 frames per light: every band change of the exposure loop
  factory     every button held at power-on from all-$AA (the factory calibration), 2,500 frames    (not the prototype)
  sanity      every button but B held at power-on from a calibrated save (the sanity check), 2,500 frames    (not the prototype)
Writes OUT_DIR/cov_<tag>_sensor.npz (ex: 1 = opcode byte executed, 2 = operand byte, as the core; dr: the union of the runs; acc: per instruction byte, 1 = writes a camera register, 2 = reads
$A000, 4 = reads the capture buffer) and OUT_DIR/sensor_model_<tag>.csv (one row per run: scenario, save, light, the number of
captures, and the registers of the last capture: reg 1 (gain, edge), reg 7 (V, E), reg 0 (O, Z), exposure C). The camera's registers
come from the core's capture log (gbcov.cam_log), so the table reads the same way for every ROM whatever its RAM layout.
"""
import argparse, csv, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
ap = argparse.ArgumentParser(); ap.add_argument('tag', choices=['jp', 'us', 'gold', 'kitty', 'proto']); ap.add_argument('rom'); ap.add_argument('savedir')
ap.add_argument('--out-dir'); a = ap.parse_args()
FOLDER = dict(jp='jp_rev_a', us='us_eu', gold='gold', kitty='hello_kitty', proto='prototype_debagame')[a.tag]
OUT = a.out_dir or os.path.join(REPO, 'roms', FOLDER, 'trace')
LADDER = [('lens covered', 0, 'led'), ('dim room, 30 lx LED', 30, 'led'), ('room, 300 lx LED', 300, 'led'), ('room, 300 lx incandescent', 300, 'incandescent'),
          ('window, 1,000 lx', 1000, 'daylight'), ('overcast, 10,000 lx', 10000, 'daylight'), ('direct sun, 100,000 lx', 100000, 'daylight')]
def S(n): return open(os.path.join(a.savedir, n + '.sav'), 'rb').read()
RETAIL = a.tag in ('jp', 'us', 'gold')
BOOT = {'zero': bytes(0x20000), 'blank_AA': b'\xaa' * 0x20000}
CAL = {'kitty': 'cond_calibrated', 'proto': None}.get(a.tag, 'CE10238211')        # a calibrated, booted save of the ROM's own set
if a.tag != 'proto':
    BOOT.update(calibrated=S(CAL), new_1B13=S('cond_factory_new_1B13'), both_bad=S('cond_calib_both_bad'), primary_bad=S('cond_calib_primary_bad'))
LIVE_SAVE = S(CAL) if CAL else S('proto_six')
# the key path from power-on to the live view, per ROM (frames, key) ; G.A etc. are the core's key bits
LIVE = {'jp': [(500, G.A), (200, G.A), (200, G.A), (300, 0)], 'us': [(500, G.A), (200, G.A), (200, G.A), (300, 0)], 'gold': [(500, G.A), (200, G.A), (200, G.A), (300, 0)],
        'kitty': [(700, G.A), (98, G.A), (300, 0)],                                       # tools/kitty_core_paths.py: 'A - A' = the camera
        'proto': [(400, G.A), (98, G.DOWN), (98, G.DOWN), (98, G.DOWN), (98, G.A), (300, 0)]}[a.tag]   # trace/menu_paths_proto.csv: MOVIE TEST
EX = np.zeros(G.ROMSZ, np.uint8); DR = np.zeros(G.ROMSZ, np.uint8); ACC = np.zeros(G.ROMSZ, np.uint8); rows = []
def start(sav, lux, light, keys=0):
    G.load_rom(a.rom); G.set_organic(1); G.reset(sav); G.cam_model(True); G.cam_unit(); G.cam_light(lux, light); G.L.gb_attach_printer(0)
    G.L.gb_cov_clear(); G.cam_log_clear(); G.keys(keys)
def harvest(scen, save, name):
    global EX, DR, ACC
    e = G.cov_exec(); EX[:] = np.where((EX == 1) | (e == 1), 1, np.where((EX != 0) | (e != 0), 2, 0))   # 1 = opcode byte, 2 = operand (the core's code)
    DR |= (G.cov_dread() != 0).astype(np.uint8); ACC |= G.cam_acc()
    lg = G.cam_log(); last = lg[-1] if lg else None
    rows.append([scen, save, name, '%.2f' % G.cam_lux(), len(lg)] + (['%02X' % last[0], '%02X' % last[1], '%02X' % last[2], '%02X%02X' % (last[3], last[4])] if last else ['', '', '', '']))
def walk(path):
    for fr, k in path:
        G.run(fr); G.keys(k); G.run(4); G.keys(0)
for name, lux, light in LADDER:
    for sv, sav in BOOT.items(): start(sav, lux, light); G.run(600); harvest('boot', sv, name)
    start(LIVE_SAVE, lux, light); walk(LIVE); G.run(900); harvest('live', CAL or 'proto_six', name)
    if a.tag != 'proto':
        start(b'\xaa' * 0x20000, lux, light, 0xFF); G.run(2500); harvest('factory', 'blank_AA', name)
        start(S('cond_factory_new_1B13') if RETAIL else S(CAL), lux, light, 0xDF); G.run(2500); harvest('sanity', 'cond_factory_new_1B13' if RETAIL else CAL, name)
start(LIVE_SAVE, 300, 'led'); walk(LIVE)                                                   # the ladder up then down, in one live view
for name, lux, light in LADDER[1:] + LADDER[::-1]:
    G.cam_light(lux, light); G.cam_log_clear(); G.run(450); harvest('steps', CAL or 'proto_six', name)
os.makedirs(OUT, exist_ok=True)
np.savez_compressed(os.path.join(OUT, 'cov_%s_sensor.npz' % a.tag), ex=EX, dr=DR, acc=ACC)
if a.out_dir: np.savez_compressed(os.path.join(OUT, 'cov.npz'), ex=EX, dr=DR, acc=ACC)   # the name merge_states.py reads (rerun_rom.py: WORK/TAG/extra/sensor)
with open(os.path.join(OUT, 'sensor_model_%s.csv' % a.tag), 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['scenario', 'save', 'light', 'lux_at_sensor', 'captures', 'reg1', 'reg7', 'reg0', 'exposure_C']); w.writerows(rows)
print('sensor_model_scenarios %s: %d runs; executed %d bytes, read %d; sensor access: %d writers of registers, %d readers of $A000, %d readers of the frame'
      % (a.tag, len(rows), (EX != 0).sum(), DR.sum(), ((ACC & 1) != 0).sum(), ((ACC & 2) != 0).sum(), ((ACC & 4) != 0).sum()))
