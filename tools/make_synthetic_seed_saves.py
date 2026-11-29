#!/usr/bin/env python3
"""Synthetic stand-ins for the 14 real camera saves that seeded the coverage runs (docs §11.9, §13; owner 2026-11-29: "create synthetic
saves with similar properties, you have all the tools"). The real saves are the owner's and are not in the repository.

  tools/make_synthetic_seed_saves.py JP.gb INTL.gb OUTDIR      (writes OUTDIR/<camera>.sav, the names the corpora use, and OUTDIR/profiles.csv)

Each save is built by the game itself in the project's core with the sensor model (docs §19.12), then shaped to the property of its row
of docs §11.9 (state of the SRAM, boots since the last reset, photos listed, FF0-FF1, calibration record):
  1. a new camera's SRAM: $AA everywhere except the calibration record (FF0-FF1 = 1B 13 or AA AA, the 12-byte vector of the row, its
     checksum; the echo in slot 16), as tools/jp/owner_id_first_boot.py;
  2. first boot with the camera's own ROM (CE... the international ROM, PC... the Japanese ROM), A on the title at frame 500 + d (d sets
     the owner ID: the six cameras of the "untouched" batch share d, so they share their ID, as the real ones share 77013356);
  3. SHOOT, then N photos (shutter, save), each of a different synthetic scene (shapes of reflectance 3-90 % under room, window or outdoor
     light, through gbcov.face_lux), the exposure loop given 450 frames to settle on each (it takes 300-400 after a large change of light); back to the main menu;
  4. as many more power-ons as the row's boot count (the boot seed at 0x2FFF follows its orbit, tools/sram_analyze.seed_orbit);
  5. the row's damage, written over the result: CE10000843 random everywhere (a dead battery, 7+ bit/byte); CE10866859 the never-written
     area and the calibration record overwritten with bytes biased towards FF / 00 / one-bit values (partly lost); CE10550742 the
     calibration record moved to FEA and 176 stray bytes in the tails (the shifted record of §3.8); CE10251329 the record 1B 13 + 00 FF x 7
     in the primary copy, AA AA + 00 FF x 7 in the echo; PC10201702 the boot seed put back to AA (listed as never booted).
The vectors: the first bytes of the row, completed with camera 1's tail (docs §18.13) where the row lists only the start. Everything is
deterministic (fixed random seeds). The saves are not committed (*.sav), this script is the record. I: the real saves differ in their
photos, their owner names and every byte the table does not list.
"""
import argparse, csv, os, sys, random
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); sys.path.insert(0, HERE)
import gbcov as G
import sram_analyze as S
ap = argparse.ArgumentParser(); ap.add_argument('jp'); ap.add_argument('intl'); ap.add_argument('out'); a = ap.parse_args()
os.makedirs(a.out, exist_ok=True)
CAM1 = [0x7E, 0x7D, 0x7D, 0x80, 0x7D, 0x7C, 0x7D, 0x7B, 0x7C, 0x7B, 0x79, 0x6A]
def vec(prefix): p = list(prefix); return bytes(p + CAM1[len(p):])
NEW = vec([0x7E, 0x7D, 0x7E, 0x7E, 0x7D, 0x7C, 0x7D, 0x7D, 0x7C, 0x7B, 0x78, 0x60])
#        camera        ROM     FF0-FF1      vector                                   boots photos  d    damage
P = [('CE10000843', 'intl', b'\x1b\x13', vec([0x7C, 0x7B, 0x7E]),                    3,  12,  40, 'dead'),
     ('CE10866859', 'intl', b'\x1b\x13', vec([0x7D, 0x7C, 0x7E]),                    7,  30,  77, 'partial'),
     ('CE10550742', 'intl', b'\x1b\x13', vec([0x7E, 0x7D, 0x7D, 0x7D, 0x7C, 0x7B, 0x7B, 0x7D]), 6, 0, 91, 'shifted'),
     ('CE10251329', 'intl', b'\x1b\x13', vec([0x7C, 0x7D]),                          4,   4,  13, 'pattern'),
     ('CE10229233', 'intl', b'\x1b\x13', vec([0x7C, 0x7B, 0x7E, 0x7C]),              7,  27,  29, ''),
     ('CE10238211', 'intl', b'\x1b\x13', vec([0x7D, 0x7E, 0x7C, 0x7D]),              1,  30,  57, ''),
     ('CE10785322', 'intl', b'\x1b\x13', vec([0x7C, 0x7E, 0x7D, 0x7E]),              6,  20,  63, ''),
     ('PC10696894', 'jp',   b'\x1b\x13', vec([0x7C, 0x7C, 0x7E, 0x80]),              5,  30,  21, ''),
     ('CE10001819', 'intl', b'\xaa\xaa', vec([0x7D, 0x7E, 0x7D, 0x7D]),              7,   9,   5, ''),
     ('CE10063189', 'intl', b'\xaa\xaa', vec([0x7E, 0x7E, 0x7E, 0x7D]),              2,   0,   5, ''),
     ('CE10517662', 'intl', b'\xaa\xaa', NEW,                                         3,   0,   5, ''),
     ('CE10811537', 'intl', b'\xaa\xaa', NEW,                                         3,   0,   5, ''),
     ('PC10584071', 'jp',   b'\xaa\xaa', NEW,                                         5,   2,   5, ''),
     ('PC10201702', 'jp',   b'\xaa\xaa', vec([0x71, 0x72, 0x72, 0x72]),              1,   1,   5, 'neverbooted')]
def rec(v):
    x = 0
    for c in v: x ^= c
    return v + bytes([(sum(v) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
def factory(tol, v):
    s = bytearray(b'\xaa' * 0x20000); r = rec(v); s[0x4FF0:0x5000] = tol + r; s[0x11FF2:0x12000] = r; return bytes(s)
LIGHTS = [(300, 'led'), (300, 'incandescent'), (1000, 'daylight'), (10000, 'daylight')]
# (not direct sun, 100,000 lx: the model's exposure loop reaches its floor, C = $0010, and the picture saturates white; open, docs §19.12)
def scene(rng):
    r = np.full((128, 128), rng.uniform(0.1, 0.5), np.float32); yy, xx = np.mgrid[0:128, 0:128]
    for _ in range(rng.randrange(3, 9)):
        cx, cy, rad = rng.randrange(128), rng.randrange(128), rng.randrange(8, 48); v = rng.uniform(0.03, 0.9)
        if rng.random() < 0.5: r[(xx - cx) ** 2 + (yy - cy) ** 2 < rad * rad] = v
        else: r[max(0, cy - rad):cy + rad, max(0, cx - rad):cx + rad] = v
    E, li = rng.choice(LIGHTS); return G.face_lux(E, reflectance=1.0, light=li) * r
def tap(k, w): G.keys(k); G.run(4); G.keys(0); G.run(w)
def cur(): return G.peek(0xD5CE), G.peek(0xD5CF)
rows = []
for name, rom, tol, v, boots, photos, d, dmg in P:
    rng = random.Random(name); G.load_rom(a.jp if rom == 'jp' else a.intl)
    G.set_organic(1); G.reset(factory(tol, v)); G.cam_model(True); G.cam_unit(); G.cam_scene(scene(rng)); G.L.gb_attach_printer(0)
    G.run(500 + d); tap(G.A, 200)                                  # title -> main menu (the owner ID is drawn now)
    if photos:
        tap(G.A, 200); tap(G.A, 300)                               # SHOOT menu -> live view
        tap(G.A, 200)                                              # the first A only opens the viewfinder
        for k in range(photos):
            G.cam_scene(scene(rng)); G.run(450); tap(G.A, 200); tap(G.A, 200)     # the exposure loop settles in 300-400 frames after a change of light; shutter, save
        tap(G.B, 60); tap(G.B, 200); tap(G.B, 200)
    b = bytearray(bytes(G.sram())); n = sum(1 for x in b[0x11B2:0x11B2 + 30] if x != 0xFF)
    assert n == photos and cur() == (0, 1), (name, n, photos, cur())
    for _ in range(boots - 1):                                     # the later power-ons
        G.reset(bytes(b)); G.run(400); b = bytearray(bytes(G.sram()))
    if dmg == 'dead':
        rr = random.Random(name + 'dead'); b = bytearray(rr.getrandbits(8) for _ in range(0x20000))
    elif dmg == 'partial':
        rr = random.Random(name + 'partial'); bias = [0xFF, 0x00, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80]
        for sl in range(1, 31):
            base = S.slot_base(sl)
            for off in range(0xFB8, 0x1000):
                if not S.expected_nonAA(sl, off) and rr.random() < 0.998: b[base + off] = rr.choice(bias) if rr.random() < 0.7 else rr.getrandbits(8)
        b[0x4FF0:0x5000] = bytes([0xF6, 0x08] + [rr.getrandbits(8) for _ in range(14)])
    elif dmg == 'shifted':
        r = rec(v); b[0x4FEA:0x4FFA] = tol + r; b[0x4FFA:0x5000] = b'\xaa' * 6
        b[0x11FF2:0x12000] = b'\xaa' * 14
        rr = random.Random(name + 'tail'); spots = [(sl, off) for sl in range(1, 31) for off in range(0xFB8, 0x1000) if not S.expected_nonAA(sl, off)]
        for sl, off in rr.sample(spots, 176): b[S.slot_base(sl) + off] = rr.getrandbits(8)
    elif dmg == 'pattern':
        b[0x4FF0:0x5000] = b'\x1b\x13' + b'\x00\xff' * 7; b[0x11FF0:0x12000] = b'\xaa\xaa' + b'\x00\xff' * 7
    elif dmg == 'neverbooted':
        b[0x2FFF] = 0xAA
    open(os.path.join(a.out, name + '.sav'), 'wb').write(bytes(b))
    st = S.status(b) if hasattr(S, 'status') else ''
    rows.append([name, rom, tol.hex(' '), ' '.join('%02X' % x for x in v), boots, photos, d, dmg or 'clean', '%02X' % b[0x2FFF],
                 bytes(b[0x2FB8:0x2FBC]).hex(), sum(1 for x in b[0x11B2:0x11B2 + 30] if x != 0xFF), bytes(b[0x4FF0:0x4FF2]).hex(' ')])
    print('%s: %s ROM, %d photos, %d boots, seed %02X, ID bytes %s, FF0-FF1 %s, %s' % (name, rom, photos, boots, b[0x2FFF], bytes(b[0x2FB8:0x2FBC]).hex(), bytes(b[0x4FF0:0x4FF2]).hex(' '), dmg or 'clean'), flush=True)
# The condition saves (coverage/save_conditions.md): each one state of the SRAM that a part of the coverage tree needs, built from the
# synthetic CE10238211 (international, 30 photos, 1B 13, a valid record) or from a new camera's SRAM.
base = bytearray(open(os.path.join(a.out, 'CE10238211.sav'), 'rb').read()); V1 = bytes(CAM1)
def put(name, b, what):
    open(os.path.join(a.out, name + '.sav'), 'wb').write(bytes(b)); rows.append([name, '-', bytes(b[0x4FF0:0x4FF2]).hex(' '), '', '', '', '', what, '%02X' % b[0x2FFF],
        bytes(b[0x2FB8:0x2FBC]).hex(), sum(1 for x in b[0x11B2:0x11B2 + 30] if x != 0xFF), bytes(b[0x4FF0:0x4FF2]).hex(' ')]); print('%s: %s' % (name, what))
put('cond_factory_new_1B13', factory(b'\x1b\x13', V1), 'a new camera: $AA + the record 1B 13 + camera 1\'s vector, never booted (first boot: formatting, owner ID)')
put('cond_factory_new_AAAA', factory(b'\xaa\xaa', NEW), 'a new camera of the newest batch: $AA + the record AA AA + its vector, never booted')
put('cond_blank_AA', b'\xaa' * 0x20000, 'all $AA, no record: the boot finds no vector (Cam_Calib_Loader), the factory calibration has its blank input')
b = bytearray(base); b[0x4FF2] ^= 0x01; put('cond_calib_primary_bad', b, 'record: primary checksum bad, echo good (primary rebuilt from the echo)')
b = bytearray(base); b[0x11FF2] ^= 0x01; put('cond_calib_echo_bad', b, 'record: echo checksum bad, primary good (echo rebuilt from the primary)')
b = bytearray(base); r = rec(bytes(x - 1 for x in CAM1)); b[0x11FF2:0x12000] = r; put('cond_calib_both_differ', b, 'record: both copies valid but different (the default vector, nothing written)')
b = bytearray(base); b[0x4FF2] ^= 0x01; b[0x11FF2] ^= 0x01; put('cond_calib_both_bad', b, 'record: both copies bad (the default vector, nothing written)')
b = bytearray(base); b[0x4FF0:0x4FF2] = b'\x00\x00'; put('cond_calib_tolerance_00', b, 'tolerance bytes 00 00: the sanity check NG on any difference')
b = bytearray(base); vb = bytearray(b[0x11B2:0x11B2 + 0x23]); vb[4] = 0xFF; blk = bytes(vb) + S.ck(vb, 0, 0x23)
b[0x11B2:0x11D7] = blk; b[0x11D7:0x11FC] = blk; put('cond_album_one_deleted', b, '30 photos, the fifth deleted in the photo vector (checksum and echo recomputed): one free frame')
with open(os.path.join(a.out, 'profiles.csv'), 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['camera', 'rom', 'ff0_ff1_made', 'vector', 'boots', 'photos', 'title_delay', 'damage', 'seed_byte', 'owner_id_bytes', 'photos_listed', 'ff0_ff1']); w.writerows(rows)
