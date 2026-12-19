"""One style for the unused-asset sheets of every ROM (owner: compact, the same for all): a title, a subtitle, then sections
(a coloured rule and a heading), each a flow of items (a caption, an address line, the picture at x2). The pictures use the project's
four greys (tools/gb_palette.py: BGB screenshots are converted). Used by tools/proto_unused_sheet.py and tools/kitty_unused_sheet.py.

  tile(data, inv) / tiles(data, w, inv) / tiles16(data, w): 2bpp tiles (8x8, or 8x16 sprite pairs) as a picture
  tmap(rom, map_offset, cols, src, show): a BG map drawn with src(id) -> flat offset of the tile (None = blank)
  side(*pictures): pictures side by side;  shot(path): a BGB screenshot in the project's greys
  sheet(title, subtitle, sections, out, check): sections = [(heading, (r, g, b), [(caption, address, picture), ...]), ...]
"""
import io, os, sys
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import gb_palette
PAL = (255, 170, 85, 0)
TCRF_COL, OWN_COL, USED_COL = (150, 60, 0), (0, 110, 140), (90, 90, 90)
def tile(data, inv=False):
    im = Image.new('L', (8, 8))
    for y in range(8):
        lo, hi = data[2 * y], data[2 * y + 1]
        for x in range(8):
            c = ((lo >> (7 - x)) & 1) | (((hi >> (7 - x)) & 1) << 1)
            im.putpixel((x, y), PAL[3 - c if inv else c])
    return im
def tiles(data, w=16, inv=False):
    n = len(data) // 16; h = (n + w - 1) // w; im = Image.new('L', (w * 8, h * 8), 255)
    for t in range(n): im.paste(tile(data[t * 16:t * 16 + 16], inv), (t % w * 8, t // w * 8))
    return im
def tiles16(data, w=16):
    """8x16 sprites: tile 2n on top of tile 2n+1, w sprites per row"""
    n = len(data) // 32; h = (n + w - 1) // w; im = Image.new('L', (w * 8, h * 16), 255)
    for s in range(n):
        im.paste(tile(data[s * 32:s * 32 + 16]), (s % w * 8, s // w * 16)); im.paste(tile(data[s * 32 + 16:s * 32 + 32]), (s % w * 8, s // w * 16 + 8))
    return im
def tmap(rom, mo, cols, src, show=(20, 18)):
    im = Image.new('L', (show[0] * 8, show[1] * 8), 255)
    for r in range(show[1]):
        for c in range(show[0]):
            o = src(rom[mo + r * cols + c])
            if o is not None: im.paste(tile(rom[o:o + 16]), (c * 8, r * 8))
    return im
def side(*ims, gap=8):
    W = sum(i.width for i in ims) + gap * (len(ims) - 1); H = max(i.height for i in ims); c = Image.new('L', (W, H), 255); x = 0
    for i in ims: c.paste(i.convert('L'), (x, 0)); x += i.width + gap
    return c
def shot(path): return gb_palette.gray(Image.open(path)).convert('L')
def _font(sz, bold=False):
    p = '/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf' % ('-Bold' if bold else '')
    return ImageFont.truetype(p, sz) if os.path.exists(p) else ImageFont.load_default()
F, FB, FT = _font(13), _font(15, True), _font(18, True)
_JP = '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
FJ = ImageFont.truetype(_JP, 13) if os.path.exists(_JP) else F
S, W, PAD = 2, 1400, 14
def _wrap(d, text, font, width):
    """Lines of text no wider than width (words kept whole; a word wider than width is broken at '_')."""
    words = []
    for wd in text.split(' '):
        while d.textlength(wd, font=font) > width and '_' in wd[1:]:
            i = wd.rfind('_', 1, max(2, int(len(wd) * width / max(1, d.textlength(wd, font=font))))); i = i if i > 0 else wd.find('_', 1)
            words.append(wd[:i + 1]); wd = wd[i + 1:]
        words.append(wd)
    lines = ['']
    for wd in words:
        t = (lines[-1] + (' ' if lines[-1] and not lines[-1].endswith('_') else '') + wd)
        if lines[-1] and d.textlength(t, font=font) > width: lines.append(wd)
        else: lines[-1] = t
    return lines
def _flow(items, y, d, img):
    """Skyline packing (owner: a compact arrangement with as little empty area as possible): the items, tallest first, each
    placed at the lowest free spot of the section (left first); a caption wraps to the width of its picture (at least 190 px)."""
    boxes = []
    for k, (cap, adr, im) in enumerate(items):
        im2 = im.resize((im.width * S, im.height * S), Image.NEAREST).convert('RGB')
        cw = max(im2.width, 190)
        cl, al = _wrap(d, cap, FJ, cw), _wrap(d, adr, F, cw)
        wid = max([im2.width] + [int(d.textlength(t, font=FJ)) for t in cl] + [int(d.textlength(t, font=F)) for t in al])
        th = 16 * len(cl) + 16 * len(al) + 2
        boxes.append((wid, th + im2.height, k, cl, al, th, im2))
    order = sorted(boxes, key=lambda b: (-b[1], -b[0], b[2]))
    span = W - 2 * PAD; G = 14; sky = [0] * (span + 1)
    for wid, h, k, cl, al, th, im2 in order:
        wid = min(wid, span); best = None
        for x in range(0, span - wid + 1, 2):
            yy = max(sky[x:x + wid])
            if best is None or yy < best[0]: best = (yy, x)
        yy, x = best
        for i in range(x, min(span + 1, x + wid + G)): sky[i] = yy + h + G
        if img is not None:
            X, Y = PAD + x, y + yy
            for j, t in enumerate(cl): d.text((X, Y + 16 * j), t, fill=(0, 0, 0), font=FJ)
            for j, t in enumerate(al): d.text((X, Y + 16 * (len(cl) + j)), t, fill=(90, 90, 90), font=F)
            img.paste(im2, (X, Y + th))
    return y + max(sky) - G + 12
def _rows(groups, y, d, img):
    """Compact but aligned by category (owner): one block per category, its small heading, then its items packed as in
    _flow (tallest first, same-size items kept in the given order) within the block only; the next category starts below."""
    for sub, items in groups:
        if not items: continue
        if img is not None: d.text((PAD, y), sub, fill=(40, 40, 40), font=FB)
        y = _flow(items, y + 24, d, img) + 4
    return y
def _draw(img, title, subtitle, sections):
    d = ImageDraw.Draw(img if img is not None else Image.new('RGB', (8, 8))); y = PAD
    if img is not None:
        d.text((PAD, y), title, fill=(0, 0, 0), font=FT); d.text((PAD, y + 24), subtitle, fill=(60, 60, 60), font=F)
    y += 52
    for head, col, items in sections:
        if not items: continue
        if img is not None: d.line([(PAD, y), (W - PAD, y)], fill=col, width=3); d.text((PAD, y + 6), head, fill=col, font=FB)
        y = (_rows if isinstance(items[0][1], list) else _flow)(items, y + 30, d, img)   # (heading, [items]) groups: aligned rows
    return y
def _same_pixels(path, im):
    """The PNG bytes depend on the Pillow / zlib version (SETUP.md): compare the pixels."""
    old = Image.open(path).convert('RGB')
    return old.size == im.size and old.tobytes() == im.convert('RGB').tobytes()

def sheet(title, subtitle, sections, out, check=False, tag='sheet'):
    H = _draw(None, title, subtitle, sections) + PAD
    im = Image.new('RGB', (W, H), (255, 255, 255)); _draw(im, title, subtitle, sections)
    buf = io.BytesIO(); im.save(buf, 'PNG', optimize=True)
    if check:
        ok = os.path.exists(out) and (open(out, 'rb').read() == buf.getvalue() or _same_pixels(out, im)); print('%s: %s' % (tag, 'fresh' if ok else 'differs: ' + out)); return 0 if ok else 1
    open(out, 'wb').write(buf.getvalue()); print('%s: %s (%d x %d)' % (tag, out, W, H)); return 0
