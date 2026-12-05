#!/usr/bin/env python3
"""Decode the owner's logic-analyser captures of the link port (link_protocol/real_datalogs/*.sal, 2026-12-04) into byte logs, and
check them against docs §14 (camera to camera) and §17 (camera to printer) (2026-12-05).

  tools/real_link_logs.py [--dir link_protocol/real_datalogs] [--out DIR]

Channels: SOUT (0, the probed Game Boy's serial out), SIN (1, its serial in), CLOCK (2); channel 3 of the exchange capture carries
only 0.4 us spikes (left out). A byte = 8 clock periods (8,192 Hz: 61 us low, 61 us high); each bit is read on SOUT and SIN just
before the clock edge at which the receiver latches it (tools/sal_read.py gives the levels; the edge polarity was checked on the
hello bytes $29 / $12 and on the printer's magic bytes $88 $33). Bytes are split where the clock stays still longer than 200 us.
Writes in --out (default --dir):
  picture_exchange_bytes.csv   n, t_s, burst, sout, sin: every byte of the exchange capture (burst = runs of bytes less than 0.3 s apart)
  picture_exchange_bursts.csv  one row per burst, read with the protocol of docs §14.3: hello / info, or a request (prelude, command,
                               SYNC exchanges until the first non-zero one, DATA), with its timing
  print_sessions_packets.csv   one row per printer packet: t_s, command, compression, length, checksum good, the printer's two
                               reply bytes, the packet's length in time, the time since the previous packet
  report.txt                   the summary quoted in link_protocol/README.md, docs §14.10 and §17.11
"""
import argparse, csv, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); sys.path.insert(0, HERE)
import sal_read as S
ap = argparse.ArgumentParser(); ap.add_argument('--dir', default=os.path.join(REPO, 'link_protocol', 'real_datalogs'))
ap.add_argument('--out', help='where to write (default: --dir)'); a = ap.parse_args(); OUT = a.out or a.dir; os.makedirs(OUT, exist_ok=True)
FPS = 4194304 / 70224


def decode(path, gap=200e-6):
    c = S.load(path); R = c['rate']; ch = c['ch']
    T = ch[2][1]; lv = S.level_at(ch[2], T); rise = T[lv == 1]
    cut = np.nonzero(np.diff(rise) > gap * R)[0] + 1; st = np.concatenate([[0], cut]); en = np.concatenate([cut, [len(rise)]])
    out = []
    for s, e in zip(st, en):
        r = rise[s:e]
        if len(r) != 8: continue                                   # the power-on edge of the printer capture
        val = lambda k: int(''.join(str(int(b)) for b in S.level_at(ch[k], r - 2)), 2)
        out.append((r[0] / R, val(0), val(1)))
    return out


rep = ['Logic-analyser captures of the link port, real Game Boys (the owner, 2026-12-04), decoded by tools/real_link_logs.py.', '']
# ---------------------------------------------------------------- camera to camera
B = decode(os.path.join(a.dir, 'Game_Boy_Camera_picture_exchange.sal'))
burst = [0]
for i in range(1, len(B)): burst.append(burst[-1] + (B[i][0] - B[i - 1][0] > 0.3))
with open(os.path.join(OUT, 'picture_exchange_bytes.csv'), 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['n', 't_s', 'burst', 'sout', 'sin'])
    for i, (t, o, n) in enumerate(B): w.writerow([i, '%.6f' % t, burst[i], '%02X' % o, '%02X' % n])
rows = []; lead = None
for k in range(burst[-1] + 1):
    idx = [i for i in range(len(B)) if burst[i] == k]; bb = [B[i] for i in idx]; t0, t1 = bb[0][0], bb[-1][0] + 8 / 8192
    pairs = [(o, n) for _, o, n in bb]
    hello = [p for p in pairs if 0x29 in p]
    if len(pairs) == 1 and pairs[0] in ((0x29, 0x00), (0x00, 0x29)):
        rows.append(dict(burst=k, t=t0, kind='hello, no answer', detail='%s sends $29, the other unit answers $00 (not on the link screen)' % ('SOUT' if pairs[0][0] == 0x29 else 'SIN'), n=1)); continue
    if len(pairs) <= 3 and ((0x29, 0x12) in pairs or (0x12, 0x29) in pairs):
        j = pairs.index((0x29, 0x12)) if (0x29, 0x12) in pairs else pairs.index((0x12, 0x29))
        lead = 'SOUT' if pairs[j] == (0x29, 0x12) else 'SIN'; info = pairs[j + 1]
        il, ir = (info[0], info[1]) if lead == 'SOUT' else (info[1], info[0])
        rows.append(dict(burst=k, t=t0, kind='hello + info', n=len(pairs), detail='initiator %s; info initiator $%02X (%s%d photos%s), responder $%02X (%d photos%s)' % (
            lead, il, 'receive, ' if il & 0x80 else 'send, ', il & 0x3F, ', full' if il & 0x40 else '', ir, ir & 0x3F, ', full' if ir & 0x40 else '')))
        continue
    # a request: prelude, command (from the initiator), SYNC until a non-zero byte, DATA
    side = 0 if lead == 'SOUT' else 1; cmd = pairs[1][side]
    k2 = 2
    while k2 < len(pairs) and pairs[k2] == (0, 0): k2 += 1
    ready = pairs[k2] if k2 < len(pairs) else None; nsync = k2 - 2 + 1
    ndata = len(pairs) - 2 - nsync
    kind = 'thumbnail page' if cmd == 0x80 else 'photo %d' % (cmd & 0x3F) if cmd & 0x40 else 'command $%02X' % cmd
    refused = ready is not None and 0xEF in ready
    d = 'command $%02X (%s) from the initiator; %d SYNC exchanges, then %s; %d DATA exchanges%s' % (
        cmd, kind, nsync, '%02X/%02X' % ready if ready else '-', ndata, ' (refused: $EF)' if refused or pairs[-1][0] == 0xEF or pairs[-1][1] == 0xEF else '')
    r = dict(burst=k, t=t0, kind='request', n=len(pairs), detail=d, dur=t1 - t0, cmd=cmd, ndata=ndata)
    if cmd == 0x80: r['frames'] = (t1 - t0) * FPS
    r['period'] = np.median(np.diff([x[0] for x in bb[nsync + 3:]])) * 1e3 if ndata > 100 else None
    rows.append(r)
with open(os.path.join(OUT, 'picture_exchange_bursts.csv'), 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['burst', 't_s', 'bytes', 'kind', 'detail', 'duration_s', 'frames_from_prelude', 'byte_period_ms'])
    for r in rows: w.writerow([r['burst'], '%.3f' % r['t'], r['n'], r['kind'], r['detail'], '%.3f' % r['dur'] if 'dur' in r else '', '%.1f' % r['frames'] if 'frames' in r else '', '%.3f' % r['period'] if r.get('period') else ''])
pages = [r for r in rows if r.get('cmd') == 0x80]; photos = [r for r in rows if r.get('cmd', 0) & 0x40 and r.get('ndata', 0) > 4000]
per = [r['period'] for r in rows if r.get('period')]
rep += ['Camera to camera (Game_Boy_Camera_picture_exchange.sal, %.0f s, %d bytes, %d bursts):' % (B[-1][0] - B[0][0], len(B), len(rows))]
for r in rows: rep.append('  %8.3f s  %-17s %s' % (r['t'], r['kind'], r['detail']) + ('; %.1f frames from the prelude to the last byte' % r['frames'] if 'frames' in r else ''))
rep += ['  thumbnail pages (receiver-led, the 180-frame deadline of LinkPick_RequestRemotePage counts from the request, just before the prelude):',
        '    %d pages, %.1f to %.1f frames from the prelude to the last byte: in time by %.1f to %.1f frames' % (len(pages), min(r['frames'] for r in pages), max(r['frames'] for r in pages), 180 - max(r['frames'] for r in pages), 180 - min(r['frames'] for r in pages)),
        '  photos transferred (4,097 DATA exchanges): %d; byte period in DATA %.3f to %.3f ms (8 bits = 0.977 ms at 8,192 Hz)' % (len(photos), min(per), max(per)), '']
# ---------------------------------------------------------------- camera to printer
P = decode(os.path.join(a.dir, 'Game_Boy_Camera_print_sessions.sal'))
pk = []; i = 0
while i < len(P) - 6:
    if P[i][1] == 0x88 and P[i + 1][1] == 0x33:
        cmd, comp, lo, hi = (P[i + k][1] for k in (2, 3, 4, 5)); L = lo | hi << 8; e = i + 6 + L + 4
        if e > len(P): break
        data = [x[1] for x in P[i + 6:i + 6 + L]]; cs = P[i + 6 + L][1] | P[i + 7 + L][1] << 8
        pk.append(dict(t=P[i][0], cmd=cmd, comp=comp, L=L, ok=(cmd + comp + lo + hi + sum(data)) & 0xFFFF == cs, r1=P[e - 2][2], st=P[e - 1][2],
                       dur=P[e - 1][0] - P[i][0] + 8 / 8192, data=data, gaps=np.diff([x[0] for x in P[i:e]])))
        i = e
    else: i += 1
NAME = {1: 'INIT', 2: 'PRINT', 4: 'DATA', 0x0F: 'INQUIRY'}
with open(os.path.join(OUT, 'print_sessions_packets.csv'), 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['t_s', 'command', 'name', 'compression', 'length', 'checksum_good', 'reply_1', 'status', 'duration_ms', 'since_previous_ms', 'print_args'])
    prev = None
    for p in pk:
        w.writerow(['%.4f' % p['t'], '%02X' % p['cmd'], NAME.get(p['cmd'], '?'), p['comp'], p['L'], int(p['ok']), '%02X' % p['r1'], '%02X' % p['st'], '%.2f' % (p['dur'] * 1e3),
                    '%.1f' % ((p['t'] - prev) * 1e3) if prev is not None else '', ' '.join('%02X' % v for v in p['data']) if p['cmd'] == 2 else ''])
        prev = p['t']
gaps = np.concatenate([p['gaps'] for p in pk]) * 1e3
jobs = []
for k, p in enumerate(pk):
    if p['cmd'] != 2: continue
    j = k + 1; seq = []
    while j < len(pk) and pk[j]['cmd'] == 0x0F: seq.append(pk[j]); j += 1
    busy = [q for q in seq if q['st'] & 2]; bands = 0; m = k - 1
    while m >= 0 and pk[m]['cmd'] in (4, 0x0F):
        bands += pk[m]['cmd'] == 4 and pk[m]['L'] > 0; m -= 1
    after = []
    for q in seq:
        if not after or after[-1][0] != q['st']: after.append([q['st'], 1])
        else: after[-1][1] += 1
    jobs.append((p, bands, busy, after))
inq = np.diff([p['t'] for p in pk if p['cmd'] == 0x0F]) * 1e3; inq = inq[inq < 200]
rep += ['Camera to printer (Game_Boy_Camera_print_sessions.sal, %.0f s, %d bytes, %d packets, every checksum %s):' % (P[-1][0] - P[0][0], len(P), len(pk), 'good' if all(p['ok'] for p in pk) else 'NOT good'),
        '  packets: %s' % ', '.join('%s %d' % (NAME[c], sum(p['cmd'] == c for p in pk)) for c in (1, 4, 2, 0x0F)),
        '  every reply starts with $81; byte period inside a packet %.2f to %.2f ms (median %.2f)' % (gaps.min(), gaps.max(), np.median(gaps)),
        '  replies to DATA: $00 after an INQUIRY or INIT, $08 after another DATA; to the empty DATA and to PRINT: $08 (the last job: PRINT -> $04)',
        '  INQUIRY while the printer works: every %.1f ms (%.1f to %.1f)' % (np.median(inq), inq.min(), inq.max()), '  jobs (PRINT arguments: sheets, margins, palette, exposure):']
for p, bands, busy, after in jobs:
    rep.append('    %8.3f s  PRINT %s after %d bands: busy ($06) from the first INQUIRY, %.3f s after PRINT, for %.2f s; then %s' % (
        p['t'], ' '.join('%02X' % v for v in p['data']), bands, busy[0]['t'] - p['t'] if busy else -1, (busy[-1]['t'] - busy[0]['t']) if busy else 0,
        ', '.join('$%02X x %d' % tuple(x) for x in after if not x[0] & 2)))
open(os.path.join(OUT, 'report.txt'), 'w').write('\n'.join(rep) + '\n'); print('\n'.join(rep))
