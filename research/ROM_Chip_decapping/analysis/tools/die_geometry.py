#!/usr/bin/env python3
"""Die geometry of the MX23C8004 from the photos in research/ROM_Chip_decapping/.

Scale 1 (whole die): array and spine edges, strip boundaries and their pitch.
Scale 2 (cell close-up): metal-line pitch, half-pitch hidden line, word lines
in the uncovered margin, strip pitch in the close-up and the scale factor.
Scale 3: is the beaded texture of the metal lines locked to the word-line grid?

usage: die_geometry.py [PHOTO_DIR] [OUT_DIR]
"""
import sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import uniform_filter1d
from scipy.signal import find_peaks

src = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..', '..')
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), '..')
WHOLE = os.path.join(src, 'MX23C8004_Pocket_Camera_whole_chip.jpg')
CELLS = os.path.join(src, 'MX23C8004_Pocket_Camera_details_obfuscated.jpg')
try:
    FONT = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22)
except OSError:
    FONT = None

def fft_period(sig, lo, hi, pad=16):
    s = (sig - sig.mean()) * np.hanning(len(sig))
    n = len(s) * pad
    f = np.abs(np.fft.rfft(s, n)); fr = np.fft.rfftfreq(n)
    m = (fr > 1 / hi) & (fr < 1 / lo)
    return 1 / fr[m][np.argmax(f[m])]

# ---------------- scale 1: whole die ----------------
g = np.asarray(Image.open(WHOLE).convert('L')).astype(float)
print('whole die image', g.shape[1], 'x', g.shape[0])
dx = np.abs(np.diff(g, axis=1))[400:2400].mean(0)
edges, _ = find_peaks(dx, height=dx.mean() + 2.5 * dx.std(), distance=5)
print('strong vertical edges x:', list(edges))
X = {'left': (112, 576), 'spine': (578, 762), 'right': (765, 1235)}   # read from the edges above and the crops
Y0, Y1 = 252, 2585
for side, (a, b) in (('left', (130, 560)), ('right', (780, 1220))):
    r = g[:, a:b].mean(1); d = r - uniform_filter1d(r, 31)
    m, _ = find_peaks(-d, prominence=3, distance=12)
    m = m[(m > 235) & (m < 2600)]
    print(f'{side} array: {len(m)} dark lines y {m[0]}..{m[-1]}, median gap {np.median(np.diff(m))}')
pitch = (Y1 - Y0) / 128
print(f'strip pitch {(Y1-Y0)}/128 = {pitch:.2f} px;',
      'FFT strips', round(fft_period(g[Y0:Y1, 130:560].mean(1), 10, 60), 2),
      'FFT spine', round(fft_period(g[Y0:Y1, 600:740].mean(1), 25, 60), 2))
for k, (a, b) in X.items():
    print(f'  {k}: x {a}-{b} ({b-a} px), y {Y0}-{Y1} ({Y1-Y0} px)')
w = np.mean([X['left'][1] - X['left'][0], X['right'][1] - X['right'][0]])
print(f'strip aspect {w:.0f} x {pitch:.2f} = {w/pitch:.1f} : 1')

im = Image.open(WHOLE).convert('RGB'); dr = ImageDraw.Draw(im)
for k, (a, b) in X.items():
    dr.rectangle((a, Y0, b, Y1), outline=(255, 0, 255) if k == 'spine' else (0, 255, 255), width=4)
for i in range(129):
    y = Y0 + i * pitch; c = (255, 255, 0) if i % 8 == 0 else (0, 200, 0)
    dr.line((95, y, 110, y), fill=c, width=2); dr.line((1237, y, 1252, y), fill=c, width=2)
    if i % 16 == 0: dr.text((40, y - 11), str(i), fill=(255, 255, 0), font=FONT)
im.resize((im.width // 2, im.height // 2)).save(os.path.join(out, 'scale1_whole_die_strips.jpg'), quality=90)
a = im.crop((60, 200, 1300, 560)); b = im.crop((60, 2400, 1300, 2700))
sheet = Image.new('RGB', (1240, 662), 'black'); sheet.paste(a, (0, 0)); sheet.paste(b, (0, 362))
sheet.save(os.path.join(out, 'scale1_top_bottom_check.jpg'), quality=90)

# ---------------- scale 2: cells ----------------
c = np.asarray(Image.open(CELLS).convert('RGB')).astype(float); L = c.mean(2)
print('close-up image', L.shape[1], 'x', L.shape[0])
col = L[260:940, 160:1600].mean(0); cc = uniform_filter1d(col - uniform_filter1d(col, 61), 5)
pk, _ = find_peaks(cc, distance=35); pk = pk + 160
P = np.polyfit(np.arange(len(pk)), pk, 1)[0]; x0 = pk[0]
print(f'metal lines: {len(pk)} fitted, pitch {P:.2f} px')
xs = np.arange(L.shape[1]); m = (xs > 180) & (xs < 1580)
ph = np.floor(((xs - x0) % P) / P * 22).astype(int)
R = c[300:900, :, 0].mean(0)
print('brightness folded on one metal pitch (22 bins, metal line at 0):',
      [int(R[m & (ph == k)].mean()) for k in range(22)])
marg = L[:, 20:120].mean(1); s = uniform_filter1d(marg - uniform_filter1d(marg, 41), 3)
wl, _ = find_peaks(-s, distance=15, prominence=1.0)
wl = wl[(wl >= 265) & (wl <= 990)]
WLP, WL0 = np.polyfit(np.arange(len(wl)), wl, 1)
print(f'word lines in the margin: {len(wl)}, y {wl[0]}..{wl[-1]}, fitted pitch {WLP:.3f} px',
      '(FFT', round(fft_period(s[270:985], 15, 30), 3), ')')
STRIP_CLOSEUP = 893   # band-to-band distance read from the row profile (top band tail y~265, bottom y~1160)
scale = STRIP_CLOSEUP / pitch
print(f'scale close-up / whole die = {STRIP_CLOSEUP}/{pitch:.2f} = {scale:.1f}')
for wpx in (464, 470):
    print(f'  strip width {wpx} px -> {wpx*scale/P:.0f} metal lines, {wpx*scale/(P/2):.0f} hidden lines')

im = Image.open(CELLS).convert('RGB'); dr = ImageDraw.Draw(im)
for k in range(40):
    x = x0 + k * P
    if x < 1600: dr.line((x, 560, x, 600), fill=(255, 255, 0), width=3)
    if x + P / 2 < 1600: dr.line((x + P / 2, 600, x + P / 2, 640), fill=(0, 255, 255), width=3)
for y in wl: dr.line((20, y, 120, y), fill=(0, 255, 0), width=2)
dr.line((160, 270, 1600, 270), fill=(255, 0, 255), width=2); dr.line((160, 985, 1600, 985), fill=(255, 0, 255), width=2)
dr.text((200, 520), f'yellow: metal lines ({P:.1f} px)', fill=(255, 255, 0), font=FONT)
dr.text((200, 650), f'cyan: hidden line at half pitch ({P/2:.1f} px)', fill=(0, 255, 255), font=FONT)
dr.text((200, 290), f'green (left margin): {len(wl)} word lines, {WLP:.2f} px', fill=(0, 255, 0), font=FONT)
im.save(os.path.join(out, 'scale2_cells_annotated.jpg'), quality=92)

# ---------------- scale 3: beads vs word-line grid ----------------
y = np.arange(260, 1000)
lines = []
for x in x0 + np.arange(32) * P:
    p = L[260:1000, int(x) - 5:int(x) + 6].mean(1); lines.append(p - uniform_filter1d(p, 61))
lines = np.array(lines)
phase = (((y - WL0) % WLP) / WLP * 22).astype(int) % 22
fold = [lines[:, phase == k].mean() for k in range(22)]
print('bead profile folded on the word-line grid (grey levels):', np.round(fold, 1),
      ' bead std', round(lines.std(), 1))
n = 8192; F = np.abs(np.fft.rfft(lines * np.hanning(lines.shape[1]), n, axis=1)).mean(0); fr = np.fft.rfftfreq(n)
i0 = np.argmin(abs(fr - 1 / WLP))
print('spectral power at the word-line period', int(F[i0]), 'vs median 15-40 px', int(np.median(F[(fr > 1/40) & (fr < 1/15)])))
im = Image.open(CELLS).convert('RGB').crop((150, 270, 650, 700)); im = im.resize((1000, 860), Image.LANCZOS)
dr = ImageDraw.Draw(im)
for i in range(32):
    Y = (WL0 + i * WLP - 270) * 2
    if 0 < Y < 860: dr.line((0, Y, 1000, Y), fill=(0, 255, 0), width=1)
im.save(os.path.join(out, 'scale3_beads_vs_wordlines.jpg'), quality=92)
