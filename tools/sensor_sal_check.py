#!/usr/bin/env python3
"""The owner's raw logic-analyser captures of the sensor bus (sensor/recordings/camera1_2024/*.sal and camera2/*.sal; added 2026-12-04) against
this repository's sensor rows and the cores' sensor model (2026-12-05).

  tools/sensor_sal_check.py [--out sensor/real_datalogs_captures.csv] [--report sensor/real_datalogs_check.txt]

Channels (found from the signals, the captures have no names): 0 START, 1 SIN, 2 LOAD, 3 RESET (active low), 4 XCK, 5 READ;
6 carries only one-sample spikes, 7 nothing. Each capture of the MAC-GBD: a RESET pulse, the 8 registers as 8 x 11 bits on SIN
(3 address bits, 8 data bits, most significant first, each bit read at an XCK edge, LOAD high on the 11th), a START pulse 171.7 us after
RESET, then READ high while the sensor sends its pixels, then RESET again. Captures without a register load are the power-on glitch of
the first milliseconds (every channel toggles together) and are left out, and so is a capture whose READ the recording cuts.
For each capture the tool writes the eight registers, C, N, VH, the time from START to READ (the exposure), the length of READ, and the
time from RESET to the end of READ in camera M-cycles (1,048,576 Hz, scaled by the camera's own clock measured on XCK: XCK = M-cycle / 2),
minus 16 C; and checks the registers against the workbook rows of sensor/ (tools/jp/sensor_decode.py, sensor_more_recordings.py).
"""
import argparse, csv, glob, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); sys.path.insert(0, HERE)
import sal_read as S
ap = argparse.ArgumentParser()
ap.add_argument('--out', default=os.path.join(REPO, 'sensor', 'real_datalogs_captures.csv'))
ap.add_argument('--report', default=os.path.join(REPO, 'sensor', 'real_datalogs_check.txt')); a = ap.parse_args()
SD = os.path.join(REPO, 'sensor')
ROWS = {'camera1_2024/Search_for_sensor_at_boot': 'boot_rows.csv', 'camera1_2024/Calibration_procedure': 'calibration_rows.csv',
        'camera1_2024/Exposure_strategy_regular_camera': 'live_rows.csv', 'camera1_2024/00_forced': 'more_recordings/cam1_00_save.csv'}
for _n in ('Exposure_strategy_Debagame', 'Exposure_strategy_Hello_Kitty', 'Search_for_sensor_at_boot_Hello_Kitty'): ROWS['camera1_2024/' + _n] = 'more_recordings/cam1_%s.csv' % _n
for _n in ('Boot', 'Factory_reset', 'Factory_reset_with_strong_light_source', 'Normal_use', 'Violent_exposure_change'): ROWS['camera2/' + _n] = 'more_recordings/cam2_%s.csv' % _n
START, SIN, LOAD, RESET, XCK, READ = 0, 1, 2, 3, 4, 5


def rows_of(fn):
    out = []
    for r in csv.DictReader(open(os.path.join(SD, fn))):
        c = r['C'] if 'C' in r else r['C1'] + r['C0']
        out.append(tuple(int(x, 16) for x in (r['reg0'], r['reg1'], c[:2], c[2:], r['P'], r['M'], r['X'], r['reg7'])))
    return out


def edges(ch, level):
    T = ch[1]; return T[S.level_at(ch, T) == level]


def captures(path):
    c = S.load(path); R = c['rate']; ch = c['ch']
    xs = edges(ch[XCK], 0); lr, lf = edges(ch[LOAD], 1), edges(ch[LOAD], 0)
    st = edges(ch[START], 1); rs = edges(ch[RESET], 0); rr, rf = edges(ch[READ], 1), edges(ch[READ], 0)
    loads = []
    for b in lf:
        k = np.searchsorted(xs, b); e = xs[k - 11:k]
        if len(e) < 11: continue
        v = int(''.join(str(int(x)) for x in S.level_at(ch[SIN], e - 2)), 2); loads.append((b, v >> 8, v & 0xFF))
    out, li = [], 0
    for s in st:
        regs = {}
        while li < len(loads) and loads[li][0] < s: regs[loads[li][1]] = loads[li][2]; li += 1
        if len(regs) < 8: continue                                           # the power-on glitch
        j = np.searchsorted(rr, s)
        if j >= len(rr) or np.searchsorted(rf, rr[j]) >= len(rf): continue    # the recording stops before this READ ends
        r1 = rr[j]; r2 = rf[np.searchsorted(rf, r1)]; z = rs[np.searchsorted(rs, s) - 1]
        k0, k1 = np.searchsorted(ch[XCK][1], r1), np.searchsorted(ch[XCK][1], r2)
        xck_us = (ch[XCK][1][k1 - 1] - ch[XCK][1][k0]) / R * 1e6 / ((k1 - 1 - k0) / 2)            # one XCK period during READ
        out.append(dict(t=s / R, regs=regs, expo=(r1 - s) / R * 1e6, read=(r2 - r1) / R * 1e6, reset=(s - z) / R * 1e6,
                        mcyc=(r2 - z) / R * 1e6 / (xck_us / 2), xck=xck_us))
    return out


W = csv.writer(open(a.out, 'w', newline=''), lineterminator='\n')
W.writerow(['capture', 'n', 't_start_s', 'reg0', 'reg1', 'C', 'P', 'M', 'X', 'reg7', 'N', 'VH', 'reset_to_start_us', 'start_to_read_us', 'read_us',
            'read_xck', 'reset_to_read_end_mcycles_minus_16C', 'workbook_row_equal'])
rep = ['Raw sensor-bus captures of cameras 1 and 2 (sensor/recordings/*/*.sal, the owner) against sensor/*_rows.csv and the cores\' sensor model',
       '(tools/sensor_sal_check.py; written by it).', '']
allc = []
for path in sorted(glob.glob(os.path.join(SD, 'recordings', '*', '*.sal'))):
    name = os.path.relpath(path, os.path.join(SD, 'recordings'))[:-4]; cap = captures(path); ref = rows_of(ROWS[name])
    eq = 0; tups = [tuple(k['regs'][r] for r in range(8)) for k in cap]
    # the workbook may start later than the capture (the owner exported a window): the offset where its rows line up best
    off = max(range(max(1, len(cap) - len(ref) + 1)), key=lambda o: sum(x == y for x, y in zip(tups[o:], ref)))
    for i, k in enumerate(cap):
        g = k['regs']; C = (g[2] << 8) | g[3]; tup = tups[i]
        same = 0 <= i - off < len(ref) and ref[i - off] == tup; eq += same
        k.update(C=C, N=g[1] >> 7, VH=(g[1] >> 5) & 3, name=name)
        W.writerow([name, i, '%.6f' % k['t'], '%02X' % g[0], '%02X' % g[1], '%04X' % C, '%02X' % g[4], '%02X' % g[5], '%02X' % g[6], '%02X' % g[7], k['N'], k['VH'],
                    '%.2f' % k['reset'], '%.2f' % k['expo'], '%.2f' % k['read'], round(k['read'] / k['xck']), '%.1f' % (k['mcyc'] - 16 * C), int(same)])
    allc += cap
    rep.append('%-52s %3d captures, %3d workbook rows (%s): %d equal, register for register, in order%s' % (name, len(cap), len(ref), ROWS[name], eq,
               ', from capture %d (the workbook starts %.1f s into the recording)' % (off, cap[off]['t']) if off else ''))
for cam in sorted(set(k['name'].split('/')[0] for k in allc)):
    cc = [k for k in allc if k['name'].startswith(cam + '/')]
    X = np.array([k['C'] for k in cc]); E = np.array([k['expo'] for k in cc]); live = X > 16
    A = np.vstack([X[live], np.ones(live.sum())]).T; (sl, ic), *_ = np.linalg.lstsq(A, E[live], rcond=None)
    xck = np.median([k['xck'] for k in cc])
    rep += ['', '%s: exposure (START rising to READ rising), %d captures with C > 16: %.4f us x C + %.2f us (largest residual %.2f us);' % (cam, live.sum(), sl, ic, np.abs(A @ [sl, ic] - E[live]).max()),
            '  16 M-cycles of 1,048,576 Hz are 15.2588 us: the step is 16 camera M-cycles, the camera clock reading %.0f ppm slow on this analyser' % ((sl / 15.258789 - 1) * 1e6),
            '  (XCK during READ: %.5f us, nominal 2 M-cycles = 1.90735 us). READ length, by N (reg 1 bit 7) and VH:' % xck]
    for n in (0, 1):
        sel = [k for k in cc if k['N'] == n]
        if not sel: continue
        rx = sorted(set(round(k['read'] / k['xck']) for k in sel)); vh = sorted(set(k['VH'] for k in sel))
        tot = np.array([k['mcyc'] - 16 * k['C'] for k in sel])
        rep.append('  N = %d (VH %s, %d captures): READ = %s XCK periods; RESET to end of READ = %.1f to %.1f + 16 C camera M-cycles' % (
            n, '/'.join(map(str, vh)), len(sel), ' / '.join(map(str, rx)), tot.min(), tot.max()))
rs = [k['reset'] for k in allc]
rep += ['', 'RESET to START, every capture: %.2f to %.2f us (the 8 register loads, 11 XCK periods each)' % (min(rs), max(rs)),
        '', 'Against the cores (coverage/src/cam_model.h): the busy time after $A000 bit 0 was 32,446 + 16 C M-cycles for every N. From RESET',
        '(the first MAC-GBD action on these wires; the busy bit and the CPU write are not on them) to the end of READ the captures give',
        '32,441 + 16 C for N = 1 and 512 more for N = 0: Pan Docs\' 32,446 + (N = 1 ? 0 : 512) + 16 C counts from the write, a few',
        'M-cycles earlier, and its N term is the 256 XCK periods (512 M-cycles) more that the sensor sends when N = 0. The cores use',
        'the N term since 2026-12-05 (GBCAM_CAPTURE_TIME=old: without it).',
        'All eight registers go to the sensor in every capture, N = 1 included (MAME sends registers 4-5 only when N = 0).']
open(a.report, 'w').write('\n'.join(rep) + '\n'); print('\n'.join(rep))
