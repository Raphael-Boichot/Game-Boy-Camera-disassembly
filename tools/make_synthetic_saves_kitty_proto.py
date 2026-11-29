#!/usr/bin/env python3
"""The synthetic save sets of Hello Kitty and the prototype (ROADMAP item 14; coverage/save_conditions.md: the same conditions as the retail
set where the code is the same, each ROM's own format otherwise).

  tools/make_synthetic_saves_kitty_proto.py KITTY.gb PROTO.gb KITTY_SAVES PROTO_OUT

Hello Kitty (KITTY_SAVES already holds the six saves the game writes itself, tools/kitty_sram_saves.py --save-dir: formatted, factory,
two_photos, puzzle_kitts, kept, erased). Its camera code is the Japanese one (bank $04), with the record at the same place ($04FF0, echo
$11FF2), so the calibration conditions of the retail set are added to its two-photo save: cond_calibrated (1B 13 + camera 1's vector,
both copies), cond_calib_primary_bad, cond_calib_echo_bad, cond_calib_both_differ, cond_calib_both_bad, cond_calib_tolerance_00, and
cond_factory_new_1B13 (all $AA + the record, never booted); kitts / nokitts are the names of tools/kitty_core_paths.py (puzzle_kitts /
formatted).
The prototype has no calibration record (no factory calibration in this build): its set is the save its own MOVIE TEST writes. From a
blank SRAM, MOVIE TEST (trace/menu_paths_proto.csv: A Down Down Down A), then A (the save screen, GAME_SEQ $0C) and A
(Yes) for N pictures, each of a different synthetic scene (as tools/make_synthetic_seed_saves.py), N = 1 and 6 (proto_one, proto_six);
plus zero and blank_AA. Deterministic.
"""
import os, random, shutil, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
K, Q, KS, QO = sys.argv[1:5]; os.makedirs(QO, exist_ok=True)
CAM1 = bytes([0x7E, 0x7D, 0x7D, 0x80, 0x7D, 0x7C, 0x7D, 0x7B, 0x7C, 0x7B, 0x79, 0x6A])
def rec(v):
    x = 0
    for c in v: x ^= c
    return v + bytes([(sum(v) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
base = bytearray(open(os.path.join(KS, 'two_photos.sav'), 'rb').read()); base[0x4FF0:0x5000] = b'\x1b\x13' + rec(CAM1); base[0x11FF2:0x12000] = rec(CAM1)
def put(n, b): open(os.path.join(KS, n + '.sav'), 'wb').write(bytes(b)); print('kitty', n)
put('cond_calibrated', base)
b = bytearray(base); b[0x4FF2] ^= 1; put('cond_calib_primary_bad', b)
b = bytearray(base); b[0x11FF2] ^= 1; put('cond_calib_echo_bad', b)
b = bytearray(base); b[0x11FF2:0x12000] = rec(bytes(x - 1 for x in CAM1)); put('cond_calib_both_differ', b)
b = bytearray(base); b[0x4FF2] ^= 1; b[0x11FF2] ^= 1; put('cond_calib_both_bad', b)
b = bytearray(base); b[0x4FF0:0x4FF2] = b'\x00\x00'; put('cond_calib_tolerance_00', b)
b = bytearray(b'\xaa' * 0x20000); b[0x4FF0:0x5000] = b'\x1b\x13' + rec(CAM1); b[0x11FF2:0x12000] = rec(CAM1); put('cond_factory_new_1B13', b)
shutil.copy(os.path.join(KS, 'puzzle_kitts.sav'), os.path.join(KS, 'kitts.sav')); shutil.copy(os.path.join(KS, 'formatted.sav'), os.path.join(KS, 'nokitts.sav'))
# the prototype
def scene(rng):
    r = np.full((128, 128), rng.uniform(0.1, 0.5), np.float32); yy, xx = np.mgrid[0:128, 0:128]
    for _ in range(rng.randrange(3, 9)):
        cx, cy, rad = rng.randrange(128), rng.randrange(128), rng.randrange(8, 48); v = rng.uniform(0.03, 0.9)
        if rng.random() < 0.5: r[(xx - cx) ** 2 + (yy - cy) ** 2 < rad * rad] = v
        else: r[max(0, cy - rad):cy + rad, max(0, cx - rad):cx + rad] = v
    E, li = rng.choice([(300, 'led'), (300, 'incandescent'), (1000, 'daylight'), (10000, 'daylight')]); return G.face_lux(E, reflectance=1.0, light=li) * r
def tap(k, w, hold=4): G.keys(k); G.run(hold); G.keys(0); G.run(w)
for name, n in (('proto_one', 1), ('proto_six', 6)):
    rng = random.Random(name); G.load_rom(Q); G.set_organic(1); G.reset(bytes(0x20000)); G.cam_model(True); G.cam_unit(); G.cam_scene(scene(rng))
    G.run(400); tap(G.A, 98); tap(G.DOWN, 98); tap(G.DOWN, 98); tap(G.DOWN, 98); tap(G.A, 300)
    assert G.peek(0xC0A0) == 0x06, ('MOVIE TEST', hex(G.peek(0xC0A0)))
    for k in range(n):
        G.cam_scene(scene(rng)); G.run(450); tap(G.A, 30, hold=70)        # the movie loop reads the keys once per capture (up to 1 s): A held 70 frames
        assert G.peek(0xC0A0) == 0x0C, ('save screen', k, hex(G.peek(0xC0A0)))
        for _ in range(4):                                                # Yes (again if the press fell between two captures)
            tap(G.A, 200, hold=70)
            if G.peek(0xC0A0) == 0x06: break
    open(os.path.join(QO, name + '.sav'), 'wb').write(bytes(G.sram())); print('proto', name, 'GAME_SEQ %02X' % G.peek(0xC0A0))
open(os.path.join(QO, 'blank_AA.sav'), 'wb').write(b'\xaa' * 0x20000)
