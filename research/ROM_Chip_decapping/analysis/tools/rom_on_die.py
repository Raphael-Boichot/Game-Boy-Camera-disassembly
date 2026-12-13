#!/usr/bin/env python3
"""Draw a 1 MB ROM image on the measured MX23C8004 cell grid and test layouts.

Grid (die_geometry.py): 2 arrays x 1024 columns x (128 strips x 32 rows) = 2048 x 4096 cells.
1. Bit-flip agreement: for each address bit A0-A19 and each data-index bit, how often the
   bit is unchanged when only that bit of the position flips (layout-independent).
2. Four plain layouts M1-M4 (address/data bits -> column / row), drawn at 1/4 size.
3. Flat-cell column orders (Macronix US5117389: two cell pitches per metal pitch, metal lines
   alternating data / virtual ground): the 4 cells around each data+ground pair in every
   order, every second group mirrored or not, every second strip flipped or not, on top of
   M1-M4 (384 variants), ranked by neighbour agreement.

usage: rom_on_die.py ROM.gb [OUT_DIR]   (the ROM is not in the repository: GBD-IMPACT8M.gb,
md5 19b50a5f67ef4f0d015e7d813370756e, from the project files)
"""
import sys, os, itertools
import numpy as np
from PIL import Image

rom = sys.argv[1]; out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), '..')
d = np.fromfile(rom, np.uint8); assert len(d) == 1 << 20
A = np.arange(1 << 20)
bits = np.unpackbits(d[:, None], axis=1, bitorder='little')      # bits[a, D]
f = lambda a, lo, n: (a >> lo) & ((1 << n) - 1)

# 1. bit-flip agreement
bank = A >> 14
for name, mask in (('whole ROM', np.ones(len(d), bool)), ('banks 08-19', (bank >= 8) & (bank <= 0x19))):
    row = []
    for k in range(20):
        b = A ^ (1 << k); s = (A < b) & mask & mask[b]
        row.append((bits[A[s]] == bits[b[s]]).mean() if s.any() else float('nan'))
    i = np.arange(8)
    dat = [(bits[mask][:, i] == bits[mask][:, i ^ (1 << j)]).mean() for j in range(3)]
    idx = np.flatnonzero(mask); r = np.random.default_rng(0).permutation(idx)
    print(f'{name}: A0..A19', ' '.join('n/a' if x != x else f'{x:.2f}' for x in row),
          '| data-index bits', ' '.join(f'{x:.2f}' for x in dat), f'| random pairs {(bits[idx] == bits[r]).mean():.2f}')

LAYOUTS = {   # x in 0..2047 (x >= 1024: right array), y in 0..4095 (strip = y // 32)
 'M1': (lambda a, D: (D // 4) * 1024 + (D % 4) * 256 + f(a, 0, 8), lambda a, D: f(a, 8, 12)),     # 256 columns per data bit, D0-3 left, D4-7 right
 'M2': (lambda a, D: f(a, 19, 1) * 1024 + D * 128 + f(a, 0, 7), lambda a, D: f(a, 7, 12)),        # A19 picks the array, 128 columns per data bit
 'M3': (lambda a, D: f(a, 19, 1) * 1024 + f(a, 0, 7) * 8 + D, lambda a, D: f(a, 7, 12)),          # as M2, the 8 bits of a byte side by side
 'M4': (lambda a, D: f(a, 19, 1) * 1024 + D * 128 + f(a, 5, 7), lambda a, D: f(a, 12, 7) * 32 + f(a, 0, 5)),  # low address bits pick the row in a strip
}

def build(fx, fy, perm=(0, 1, 2, 3), mirror_grp=0, mirror_strip=0):
    img = np.zeros((4096, 2048), np.uint8); P = np.array(perm)
    for D in range(8):
        x = fx(A, D); y = fy(A, D)
        side, c = x // 1024, x % 1024; g, j = c // 4, c % 4
        pj = P[j]
        if mirror_grp: pj = np.where(g % 2 == 1, 3 - pj, pj)
        if mirror_strip:
            s, r = y // 32, y % 32; y = s * 32 + np.where(s % 2 == 1, 31 - r, r)
        img[y, side * 1024 + g * 4 + pj] = bits[:, D]
    return img

def score(img):
    h = img[:, 1:] == img[:, :-1]; h[:, 1023] = False
    return h.sum() / (h.size - 4096), (img[1:] == img[:-1]).mean()

def preview(img):
    sm = (img * 255).reshape(1024, 4, 512, 4).mean((1, 3)).astype(np.uint8)
    pv = np.full((1024, 536), 128, np.uint8); pv[:, :256] = sm[:, :256]; pv[:, 280:] = sm[:, 256:]
    return pv

def sheet(pvs, path):
    W = sum(p.shape[1] for p in pvs) + 30 * (len(pvs) - 1); s = np.full((1024, W), 255, np.uint8); x = 0
    for p in pvs: s[:, x:x + p.shape[1]] = p; x += p.shape[1] + 30
    Image.fromarray(s).save(path)

# 2. plain layouts
sheet([preview(build(*LAYOUTS[k])) for k in LAYOUTS], os.path.join(out, 'rom_on_die_layouts_M1-M4.png'))

# 3. flat-cell orders
res = []
for name, (fx, fy) in LAYOUTS.items():
    for perm in itertools.permutations(range(4)):
        if perm[0] > perm[3]: continue
        for mg in (0, 1):
            for ms in (0, 1):
                sh, sv = score(build(fx, fy, perm, mg, ms)); res.append((sh + sv, sh, sv, name, perm, mg, ms))
res.sort(reverse=True)
print(f'{len(res)} flat-cell variants; best 6 (H = side-by-side agreement, V = row-to-row):')
for r in res[:6]: print(f'  {r[3]} order {r[4]} group-mirror {r[5]} strip-flip {r[6]}: H {r[1]:.4f} V {r[2]:.4f}')
for name in LAYOUTS:
    sub = [r for r in res if r[3] == name]
    ident = [r for r in sub if r[4] == (0, 1, 2, 3) and not r[5] and not r[6]][0]
    print(f'  {name}: plain H {ident[1]:.4f} V {ident[2]:.4f}; best {sub[0][4:]} H {sub[0][1]:.4f} V {sub[0][2]:.4f}')
best = {}
for r in res:
    best.setdefault(r[3], r)
pick = [best['M1'], best['M2'], best['M4']]
imgs = [build(*LAYOUTS[r[3]], r[4], r[5], r[6]) for r in pick]
sheet([preview(i) for i in imgs], os.path.join(out, 'rom_on_die_flatcell_best.png'))
Image.fromarray(imgs[0][1200:1456, 0:512] * 255).resize((1024, 512), Image.NEAREST).save(
    os.path.join(out, 'rom_on_die_flatcell_M1_crop.png'))
