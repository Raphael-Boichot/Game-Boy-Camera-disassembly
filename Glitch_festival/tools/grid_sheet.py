#!/usr/bin/env python3
"""Rows x columns sheet of BGB screenshots: grid_sheet.py OUT.png DIR PREFIX ROW1,ROW2,... COL1,COL2,... [--scale 2]
Picture DIR/PREFIX<row>_<col>.bmp, row label on the left."""
import sys
from PIL import Image, ImageDraw
out, d, pre, rows, cols = sys.argv[1:6]; sc = int(sys.argv[7]) if len(sys.argv) > 7 else 2
rows, cols = rows.split(','), cols.split(',')
W = Image.new('RGB', (110 + len(cols) * 164, len(rows) * 150 + 12), 'white'); dr = ImageDraw.Draw(W)
for j, c in enumerate(cols): dr.text((110 + j * 164, 0), c, fill='black')
for i, r in enumerate(rows):
    dr.text((2, 12 + i * 150 + 60), r, fill='black')
    for j, c in enumerate(cols):
        try: W.paste(Image.open('%s/%s%s_%s.bmp' % (d, pre, r, c)).convert('RGB'), (110 + j * 164, 12 + i * 150))
        except FileNotFoundError: pass
W.resize((W.width * sc, W.height * sc), Image.NEAREST).save(out); print(out)
