#!/usr/bin/env python3
"""The two download streams in the prototype's leftovers, and what each of the last plain leftover runs is made of (2026-11-29; owner:
"go for the 76 leftovers runs from the prototype").

  tools/proto_leftover_streams.py PROTO.gb [--csv roms/prototype_debagame/assets/download_streams_proto.csv] [--runs]

Two record formats of the image an older build was sent in to the development hardware, both found as runs of bytes (C, measured):
  * type 1 (tools/proto_names.py step 5c): 01 BB LL LH NL NH + N data bytes: bank BB, load address LH:LL, N up to $3FA; a chain when the
    next header follows the data and loads the next address in the same bank (the image cut in 1 KB packets);
  * type A0 (new here): A0 NL NH, then N bytes: D0 BB LL LH, the data, and a checksum byte that makes the sum of the whole record
    (A0 to the checksum) $00; BB = $05 for load addresses $0000-$3FFF and $06 for $4000-$7FFF in the chain of banks $1D-$1E. Beside them
    command records 9C 09 00 88 14 05 xx 88 20 05 yy + checksum (the same sum rule; what the command does is not known).
    A record is "verified" when its checksum holds; a header whose record runs into bytes written over later (an array, the bank-number
    bytes) is listed unverified.
The banks $1D-$1E chain (A0) and the bank $20 chain (type 1) load the same image: the older build's bank 0 at $197F-$3FFF then its bank 1
($4000-$7FFF), the same load addresses ($1B84, $2812, $29ED, $345B, $3855 ...), and where both hold the same address the same bytes.
--csv writes every record (bank:addr in this ROM, format, load bank, load address, data bytes, verified, chain). --runs prints, for each
plain leftover run (group "leftover" of disasm/sym_settled_unused_proto.csv), the part of it each record covers (checksum of the record
before, header, data with its load addresses, command record) and the bytes no record covers.
"""
import argparse, csv, os
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); P = os.path.join(REPO, 'roms', 'prototype_debagame')
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--csv', default=os.path.join(P, 'assets', 'download_streams_proto.csv')); ap.add_argument('--runs', action='store_true')
a = ap.parse_args(); R = open(a.rom, 'rb').read()
def F(b, ad): return ad if b == 0 else b * 0x4000 + ad - 0x4000
def nm(o): return '%02X:%04X' % (o // 0x4000, o % 0x4000 + (0x4000 if o >= 0x4000 else 0))
recs = []                                   # (offset, format, load bank, load address, data bytes, verified)
# type A0 / 9C: checksum-verified records, and A0 headers whose record does not verify
for o in range(len(R) - 8):
    if R[o] == 0xA0 and R[o + 3] == 0xD0 and R[o + 4] < 0x40:
        ln = R[o + 1] | R[o + 2] << 8
        if not 5 < ln <= 0x405 or o + 3 + ln > len(R): continue
        ok = sum(R[o:o + 3 + ln]) & 0xFF == 0
        if not ok and ln == 0x11: continue                      # A0 11 00 D0 ... inside code (and b / ld de,...): no record
        recs.append((o, 'A0', R[o + 4], R[o + 5] | R[o + 6] << 8, ln - 5, ok))
    elif R[o] == 0x9C and R[o + 1] == 0x09 and R[o + 2] == 0 and sum(R[o:o + 12]) & 0xFF == 0 and R[o + 3] == 0x88:
        recs.append((o, '9C', None, None, 8, True))
# type 1: chains of headers, each loading the next address of the same bank
H = {}
for o in range(0x4000, len(R) - 6):
    if R[o] != 1 or R[o + 1] >= 0x40: continue
    ln = R[o + 4] | R[o + 5] << 8
    if 0 < ln <= 0x3FA: H[o] = ln
def nxt(o):
    n = o + 6 + H[o]
    if n in H and R[n + 1] == R[o + 1] and (R[n + 2] | R[n + 3] << 8) == (R[o + 2] | R[o + 3] << 8) + H[o]: return n
chain = set(); prev = {}
for o in H:
    n = nxt(o)
    if n: prev[n] = o
for o in H:
    if o in prev: continue
    c = [o]
    while nxt(c[-1]): c.append(nxt(c[-1]))
    if len(c) >= 2: chain |= set(c)
for o in sorted(chain): recs.append((o, '1', R[o + 1], R[o + 2] | R[o + 3] << 8, H[o], True))
recs.sort()
os.makedirs(os.path.dirname(a.csv), exist_ok=True)
with open(a.csv, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['at', 'format', 'load_bank', 'load_addr', 'data_bytes', 'verified'])
    for o, fm, lb, la, n, ok in recs: w.writerow([nm(o), fm, '' if lb is None else '%02X' % lb, '' if la is None else '%04X' % la, n, 'checksum' if fm != '1' and ok else ('chain' if fm == '1' else 'no')])
print('proto_leftover_streams: %d records (A0 %d, %d of them verified; 9C %d; type 1 in chains %d) -> %s' % (
    len(recs), sum(1 for r in recs if r[1] == 'A0'), sum(1 for r in recs if r[1] == 'A0' and r[5]), sum(1 for r in recs if r[1] == '9C'), sum(1 for r in recs if r[1] == '1'), os.path.relpath(a.csv, REPO)))
if a.runs:
    part = {}                                # flat offset -> description
    for o, fm, lb, la, n, ok in recs:
        if fm == 'A0':
            for i in range(7): part[o + i] = ('A0 header (%s: load %02X:%04X, %d data bytes)' % ('checksum verified' if ok else 'record not verified', lb, la, n), None)
            for i in range(n): part[o + 7 + i] = ('A0 data', (lb, la + i))
            part[o + 7 + n] = ('A0 checksum', None)
        elif fm == '9C':
            for i in range(12): part[o + i] = ('9C command record', None)
        else:
            for i in range(6): part[o + i] = ('type-1 header (load %02X:%04X, %d data bytes)' % (lb, la, n), None)
            for i in range(n): part[o + 6 + i] = ('type-1 data', (lb, la + i))
    for r in csv.DictReader(open(os.path.join(P, 'disasm', 'sym_settled_unused_proto.csv'))):
        if r['group'] != 'leftover': continue
        s = F(int(r['bank'], 16), int(r['addr'], 16)); n = int(r['size']); segs = []
        for i in range(s, s + n):
            k, ad = part.get(i, ('no record', None))
            if segs and segs[-1][0] == k: segs[-1][1] += 1; segs[-1][3] = ad
            else: segs.append([k, 1, ad, ad])
        if any(x[0] != 'no record' for x in segs):
            print(r['name'], n, '; '.join('%s %d%s' % (k, c, (' (%02X:%04X-%04X)' % (a1[0], a1[1], a2[1])) if a1 else '') for k, c, a1, a2 in segs))
