#!/usr/bin/env python3
"""The prototype's digit array (banks $11-$19) read as fixed-width fields, and the byte stream it holds (2026-12-07).

  tools/proto_grid_fields.py PROTO.gb [--fields roms/prototype_debagame/assets/grid_digits_fields_proto.csv]
                             [--stream roms/prototype_debagame/assets/grid_digits_stream_proto.txt]

Column = ROM offset mod 381 (as tools/proto_grids.py --continuous). A row counts when its 381 bytes are all $30-$3F and none lies in a
bank's first $200 bytes or on its bank-number byte. Measured (C):
  * the boundaries are the columns where a value changes in 3 % of the rows or more; between them, the fields: the share of rows in
    which each field is one repeated value, and the share of all changes that fall on a boundary;
  * fields 11 and 12 against fields 9 and 10, field 0 against the previous row's field 10: the rows are windows on one stream;
  * the stream: the 10 values of fields 1-10 of each row, a value per hex digit ($30 + n, n = 0-15: 0-9 then : ; < = > ? for A-F),
    two digits a byte, high digit first; a row that does not count gives 10 unknown digits ('..' in the dump);
  * the same fields on the binary array (banks $08-$10): the share of rows where each is one repeated value, and its values.
"""
import argparse, csv, os, hashlib
from collections import Counter
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); P = os.path.join(REPO, 'roms', 'prototype_debagame')
ap = argparse.ArgumentParser(); ap.add_argument('rom')
ap.add_argument('--fields', default=os.path.join(P, 'assets', 'grid_digits_fields_proto.csv'))
ap.add_argument('--stream', default=os.path.join(P, 'assets', 'grid_digits_stream_proto.txt'))
a = ap.parse_args(); D = np.frombuffer(open(a.rom, 'rb').read(), np.uint8).astype(int)
if hashlib.md5(D.astype(np.uint8).tobytes()).hexdigest() != '19b50a5f67ef4f0d015e7d813370756e':
    raise SystemExit('proto_grid_fields: expected the image as dumped (md5 19b50a5f...)')
W = 381

def rows(b0, b1, digits):
    s, e = b0 * 0x4000, b1 * 0x4000
    out = []
    for r0 in range(s + (-s) % W, e - W + 1, W):
        o = np.arange(r0, r0 + W) % 0x4000
        row = D[r0:r0 + W]
        ok = not ((o < 0x200) | (o == 0x3FFF)).any() and (not digits or ((row >= 0x30) & (row <= 0x3F)).all())
        out.append((r0, row - (0x30 if digits else 0), ok))
    return out

dig = rows(0x11, 0x1A, True)
R = np.array([r for _, r, ok in dig if ok])
nf = R[(R != R[:, :1]).any(1)]
chg = (nf[:, 1:] != nf[:, :-1]).mean(0)
cuts = [0] + [int(c) + 1 for c in np.flatnonzero(chg >= 0.03)] + [W]
F = [(cuts[i], cuts[i + 1]) for i in range(len(cuts) - 1)]
allchg = (nf[:, 1:] != nf[:, :-1])
on_b = allchg[:, [c - 1 for c in cuts[1:-1]]].sum() / allchg.sum()
uni = [float(((R[:, x:z] == R[:, x:x + 1]).all(1)).mean()) for x, z in F]
print(f'digit array: {len(dig)} rows, {len(R)} complete ({len(nf)} not of one value); {len(F)} fields, widths {[z - x for x, z in F]}')
print(f'  share of changes on the {len(cuts) - 2} boundaries: {on_b:.3f}; fields of one repeated value: min share {min(uni):.3f}')
with open(a.fields, 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['field', 'first_column', 'last_column', 'width', 'share_rows_one_value', 'role'])
    for i, (x, z) in enumerate(F):
        role = 'previous row field 10' if i == 0 else ('copy of field %d' % (i - 2) if i >= len(F) - 2 else 'digit %d of the row' % i)
        w.writerow([i, x, z - 1, z - x, f'{uni[i]:.3f}', role])

# windows on one stream
c = Counter(); stream = []; prev = None
for r0, row, ok in dig:
    if not ok or not all((row[x:z] == row[x]).all() for x, z in F):
        stream += [None] * 10; prev = None; continue
    v = [int(row[x]) for x, z in F]
    c['rows'] += 1; c['f11=f9'] += v[11] == v[9]; c['f12=f10'] += v[12] == v[10]
    if prev is not None: c['pairs'] += 1; c['f0=prev f10'] += v[0] == prev[10]
    stream += v[1:11]; prev = v
print(f"  rows read: {c['rows']}; field 11 = field 9 in {c['f11=f9']}, field 12 = field 10 in {c['f12=f10']}; "
      f"field 0 = previous row's field 10 in {c['f0=prev f10']} of {c['pairs']} consecutive pairs")
by = ['..' if stream[i] is None or stream[i + 1] is None else '%X%X' % (stream[i], stream[i + 1]) for i in range(0, len(stream) - 1, 2)]
known = [x for x in by if x != '..']
print(f'  stream: {len(by)} bytes ({len(known)} known, {sum(x != "00" for x in known)} not $00), first row at ROM offset ${dig[0][0]:05X}')
with open(a.stream, 'w') as f:
    f.write('# tools/proto_grid_fields.py: the byte stream of the digit array (banks $11-$19), 5 bytes per 381-byte row, row 0 at ROM offset $%05X;\n' % dig[0][0])
    f.write('# offset = byte index in the stream (row = offset // 5); .. = a row that lies on a bank head or bank-number byte (unknown)\n')
    for i in range(0, len(by), 16): f.write('%04X  %s\n' % (i, ' '.join(by[i:i + 16])))

# the same fields on the binary array
B = np.array([r for _, r, ok in rows(0x08, 0x11, False) if ok])
ub = [float(((B[:, x:z] == B[:, x:x + 1]).all(1)).mean()) for x, z in F[1:11]]
vals = Counter(int(r[x]) for r in B for x, z in F[1:11])
print(f'binary array: {len(B)} complete rows; fields 1-10 of one value in shares {[round(u, 2) for u in ub]}; values {vals.most_common(6)}')
