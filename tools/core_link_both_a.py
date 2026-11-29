#!/usr/bin/env python3
"""Both players press A on the link screen at the same time: which pairs end inconsistent, and does B get them out? (2026-11-29, owner: "go as
you proposed"; docs §14.2, the case "observed once, not analysed further").

  tools/core_link_both_a.py ROM SAVEDIR [--report roms/jp_rev_a/trace/link_both_a_jp.csv]

The host of tools/core_link_retail.py (two copies of coverage/src/gbcov8.c run in turn 16 cycles at a time, transfers joined on the same cycle,
the sensor model at its default light), both units on synthetic saves (CE10785322, 20+ photos, and CE10063189, no photo), both with the key
path of the link screen (tools/jp/bgb_link.py: B, Select, Up, A, Down, A = mode $0E), then both press A. Unit 2 runs `phase` cycles ahead of
unit 1 (0 to one frame in 16 steps) and presses A `lag` frames later (0-3). After 1,500 frames each unit's mode:state and the hello flags $DC45 /
$DC51 are read; then both press B once and 600 frames later their mode:state is read again. A pair is "inconsistent" when one unit is in an
exchange state and the other is not, after the 1,500 frames.
"""
import argparse, csv, os, shutil, subprocess, tempfile, ctypes as C
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('savedir'); ap.add_argument('--report', default=os.path.join(REPO, 'roms', 'jp_rev_a', 'trace', 'link_both_a_jp.csv')); a = ap.parse_args()
FRAME, SL = 70224, 16
BIT = dict(Right=1, Left=2, Up=4, Down=8, A=16, B=32, Select=64, Start=128)
TMP = tempfile.mkdtemp(prefix='link_both_a_'); LIBS = []
for n in ('a', 'b'):
    p = os.path.join(TMP, 'gbcov8_%s.so' % n)
    subprocess.check_call(['cc', '-O2', '-shared', '-fPIC', '-o', p, os.path.join(REPO, 'coverage', 'src', 'gbcov8.c'), '-lm']); LIBS.append(C.CDLL(p))
for L in LIBS:
    L.gb_load_rom.argtypes = [C.c_char_p]; L.gb_reset.argtypes = [C.c_char_p, C.c_size_t]
    L.gb_set_keys.argtypes = [C.c_uint8]; L.gb_peek.argtypes = [C.c_uint16]; L.gb_peek.restype = C.c_uint8
    L.gb_run_link.argtypes = [C.c_int]; L.gb_run_link.restype = C.c_int64
    L.gb_link_out.restype = C.c_uint8; L.gb_link_cd.restype = C.c_int32; L.gb_link_sc.restype = C.c_uint8; L.gb_link_sb.restype = C.c_uint8
    L.gb_link_set_rx.argtypes = [C.c_uint8]; L.gb_link_deliver.argtypes = [C.c_uint8, C.c_int32]
    L.gb_link_enable.argtypes = [C.c_int]; L.gb_set_organic.argtypes = [C.c_int]
    assert L.gb_load_rom(a.rom.encode()) > 0
def S(n): return open(os.path.join(a.savedir, n + '.sav'), 'rb').read()
COMMON = [('B', 12, 60), ('Select', 8, 100), ('Up', 8, 60), ('A', 8, 150), ('Down', 8, 60), ('A', 8, 200)]
def demo(seq, boot=403):
    k = [0] * boot
    for x, hold, wait in seq: k += [BIT.get(x, 0)] * hold + [0] * wait
    return k
def run(phase, lag):
    U = []
    for L, sv, extra in ((LIBS[0], 'CE10785322', 0), (LIBS[1], 'CE10063189', lag)):
        s = S(sv); L.gb_reset(s, len(s)); L.gb_set_organic(1); L.gb_link_enable(1)
        keys = demo(COMMON + [('-', 1, 300 + extra), ('A', 8, 1500 - extra), ('B', 8, 600)])
        U.append(dict(L=L, t=0, keys=keys, pend=None, snap={}))
    U[1]['t'] = -phase                                     # unit 2 is `phase` cycles ahead: its key frames start that much earlier
    mark = (len(demo(COMMON)) + 300 + 8 + 1500) * FRAME; end = len(U[0]['keys']) * FRAME
    while min(u['t'] for u in U) < end:
        i = 0 if U[0]['t'] <= U[1]['t'] else 1; u = U[i]; p = U[1 - i]; L = u['L']; PL = p['L']
        f = max(u['t'], 0) // FRAME; L.gb_set_keys(u['keys'][f] if f < len(u['keys']) else 0)
        r = L.gb_run_link(SL); u['t'] += r >> 2; ev = r & 3
        if 'mid' not in u['snap'] and u['t'] >= mark: u['snap']['mid'] = (L.gb_peek(0xD5CE), L.gb_peek(0xD5CF), L.gb_peek(0xDC45), L.gb_peek(0xDC51))
        if ev & 1:
            b = L.gb_link_out(); psc = PL.gb_link_sc()
            if psc & 0x81 == 0x80: L.gb_link_set_rx(PL.gb_link_sb()); PL.gb_link_deliver(b, L.gb_link_cd())
            elif psc & 0x81 == 0x81 and PL.gb_link_cd() > 0: L.gb_link_set_rx(PL.gb_link_out()); PL.gb_link_set_rx(b)
            else: L.gb_link_set_rx(0xFF); u['pend'] = b
        if ev & 2 and p['pend'] is not None and PL.gb_link_cd() > 0:
            PL.gb_link_set_rx(L.gb_link_sb()); L.gb_link_deliver(p['pend'], PL.gb_link_cd()); p['pend'] = None
        if u['pend'] is not None and L.gb_link_cd() <= 0: u['pend'] = None
    return [(u['snap'].get('mid'), (u['L'].gb_peek(0xD5CE), u['L'].gb_peek(0xD5CF))) for u in U]
rows = []
for lag in (0, 1, 2, 3):
    for phase in ([k * FRAME // 16 for k in range(16)] if lag == 0 else [0]):
        (m1, e1), (m2, e2) = run(phase, lag)
        incons = (m1[0] == 0x0E and m1[1] not in (0, 1)) != (m2[0] == 0x0E and m2[1] not in (0, 1)) or (m1[:2] != m2[:2] and 0x0E in (m1[0], m2[0]))
        rows.append([lag, phase, '%02X:%02X' % m1[:2], m1[2], m1[3], '%02X:%02X' % m2[:2], m2[2], m2[3], '%02X:%02X' % e1, '%02X:%02X' % e2])
        print('lag %d phase %5d: unit1 %s DC45=%d DC51=%d | unit2 %s DC45=%d DC51=%d | after B: %s %s' % tuple(rows[-1]), flush=True)
shutil.rmtree(TMP, ignore_errors=True)
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['lag_frames', 'phase_cycles', 'unit1_end', 'unit1_DC45', 'unit1_DC51', 'unit2_end', 'unit2_DC45', 'unit2_DC51', 'unit1_after_B', 'unit2_after_B']); w.writerows(rows)
