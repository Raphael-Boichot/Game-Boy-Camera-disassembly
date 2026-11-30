#!/usr/bin/env python3
"""The camera's random numbers, simulated from the code: how often each face of the result screen comes up, and what the refill does
(2026-11-29, owner: "go as you proposed"; docs §16.24 Totaka's Song, §2 the RNG table).

  tools/jp/rng_faces.py ROM [--report roms/jp_rev_a/experiments/easy_wins/totaka/rng_faces.csv]

The generator (bank 0, C; the same bytes in the international, Gold and Hello Kitty ROMs, found by the loop's bytes; the prototype has none): Rng_Init (00:091A) seeds a 55-byte table from SRAM $AFFF with the order table Rng_InitOrder (00:0977) and
modulus $FF (Knuth's subtractive scheme), then runs Rng_Refill three times; Rng_Next (00:08F9) hands out the 55 bytes in turn and calls
Rng_Refill after the 55th. Rng_Refill (00:09AD) has two loops, 24 and 31 passes of `ld a,[bc] ; sub [hl] ; (add d) ; ld [bc],a`, but
neither advances BC or HL, so each loop rewrites one byte only: table[0] -= table[$1F] 24 times, then table[$18] -= table[0] 31 times.
The other 53 bytes never change after the seeding. This tool runs exactly that, for every seed 0-254, over 20 rounds of 55 numbers, and
counts the face the result-screen picker 09:7346 would take from each number (A = floor(3R / 256)) and how many table bytes ever change.
"""
import argparse, collections, csv, os
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--report', default=os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'roms', 'jp_rev_a', 'experiments', 'easy_wins', 'totaka', 'rng_faces.csv')); a = ap.parse_args()
R = open(a.rom, 'rb').read()
LOOP = bytes.fromhex('0a96300182021d20f7')          # ld a,[bc] ; sub [hl] ; jr nc,+1 ; add d ; ld [bc],a ; dec e ; jr nz,-9: no inc bc / inc hl
at = R.find(LOOP); assert 0 < at < 0x4000 and R.count(LOOP) == 2, 'no refill loop of this kind in bank 0'
ORDER = list(R[at - 12 - 54:at - 12]); D = 0xFF     # Rng_InitOrder ends where Rng_Refill starts (Japanese 00:0977 / 00:09AD; the loop at +12)
print('refill loop at 00:%04X, order table at 00:%04X' % (at, at - 66))
def refill(T):
    for _ in range(0x18): v = T[0] - T[0x1F]; T[0] = v + D if v < 0 else v
    for _ in range(0x1F): v = T[0x18] - T[0]; T[0x18] = v + D if v < 0 else v
def init(seed):
    T = [0] * 55; s = seed
    while s >= D: s -= D
    T[0x36] = s; e = 1; tmp = s
    for c in ORDER:
        T[c] = e; v = tmp - e; e = v + D if v < 0 else v; tmp = T[c]
    for _ in range(3): refill(T)
    return T
rows = []; tot = collections.Counter(); changing = collections.Counter()
for seed in range(255):
    T = init(seed); seq = []
    for k in range(55 * 20):
        if k and k % 55 == 0: refill(T)
        seq.append(T[k % 55])
    f = collections.Counter((3 * r) >> 8 for r in seq); tot.update(f)
    ch = sum(1 for i in range(55) if len(set(seq[i::55])) > 1); changing[ch] += 1
    rows.append([seed, f[0], f[1], f[2], ch, len(set(seq))])
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as fo:
    w = csv.writer(fo, lineterminator='\n'); w.writerow(['seed', 'face0_tune28', 'face1_tune29', 'face2_tune30', 'table_bytes_that_change', 'distinct_values']); w.writerows(rows)
n = sum(tot.values())
print('faces over all seeds: ' + ', '.join('A=%d %.1f %%' % (k, 100 * v / n) for k, v in sorted(tot.items())))
print('table bytes that ever change after seeding, per seed:', dict(changing))
