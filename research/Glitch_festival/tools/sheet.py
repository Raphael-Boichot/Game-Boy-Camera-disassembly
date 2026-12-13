#!/usr/bin/env python3
"""Contact sheet of BGB screenshots: sheet.py OUTDIR PREFIX OUT.png [--cols 8] [--scale 1]
Every OUTDIR/PREFIX*.bmp in name order, labelled with the hex value at the end of its name."""
import argparse, glob, os
from PIL import Image, ImageDraw
ap = argparse.ArgumentParser(); ap.add_argument('dir'); ap.add_argument('prefix'); ap.add_argument('out')
ap.add_argument('--cols', type=int, default=8); ap.add_argument('--scale', type=int, default=1); ap.add_argument('--part', type=int, default=-1, help='which _-separated part of the name is the label')
a = ap.parse_args()
fs = sorted(glob.glob(os.path.join(a.dir, a.prefix + '*.bmp')))
rows = (len(fs) + a.cols - 1) // a.cols
W = Image.new('RGB', (a.cols * 164, rows * 158), 'white'); d = ImageDraw.Draw(W)
for i, f in enumerate(fs):
    x, y = (i % a.cols) * 164, (i // a.cols) * 158
    W.paste(Image.open(f).convert('RGB'), (x + 2, y + 12))
    d.text((x + 2, y), '$' + os.path.basename(f)[:-4].split('_')[a.part].replace('eff', ''), fill='black')
if a.scale > 1: W = W.resize((W.width * a.scale, W.height * a.scale), Image.NEAREST)
W.save(a.out); print(a.out, len(fs), 'pictures')
