#!/usr/bin/env python3
"""Build the "Who are you running from?" demo save.

  build_wave_demo.py BASE.sav OUT.sav [--rgbds DIR] [--text TEXT]

BASE.sav: a 128 KiB camera save with valid blocks (sensor/recordings/camera1_2024/00_save.sav in this repository).
The album of OUT.sav holds 3 photos: the title picture with the hot spot (slot 1), then the two photos that are the demo
(slot 5 = tables and entry jump, slot 6 = program). The other slots of the base keep their bytes and are listed as free.
Needs rgbasm and rgblink 1.0 (tools/setup_env.sh installs them).
"""
import argparse, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, '..', 'tools'))
import glitch_save as GS
import sram_analyze as S

EFFECT = 0xDD                # hot-spot effect whose handler address is $AF09 on the three ROMs
ENTRY = bytes.fromhex('C300B0')                      # jp $B000, at tag offset F09 of slot 5
VECTOR = [0, 0xFF, 0xFF, 0xFF, 1, 2] + [0xFF] * 24   # slot 1 = photo 1, slot 5 = photo 2, slot 6 = photo 3
# 5 x 7 letters, one byte per column, bit 0 at the top, characters $20-$7A
FONT = bytes.fromhex('0000000000' '00005F0000' '0007000700' '147F147F14' '242A7F2A12' '2313086462' '3649552250' '0005030000'
                     '001C224100' '0041221C00' '14083E0814' '08083E0808' '0050300000' '0808080808' '0060600000' '2010080402'
                     '3E5149453E' '00427F4000' '4261514946' '2141454B31' '1814127F10' '2745454539' '3C4A494930' '0171090503'
                     '3649494936' '064949291E' '0036360000' '0056360000' '0814224100' '1414141414' '0041221408' '0201510906'
                     '324979413E' '7E1111117E' '7F49494936' '3E41414122' '7F4141221C' '7F49494941' '7F09090901' '3E4149497A'
                     '7F0808087F' '00417F4100' '2040413F01' '7F08142241' '7F40404040' '7F020C027F' '7F0408107F' '3E4141413E'
                     '7F09090906' '3E4151215E' '7F09192946' '4649494931' '01017F0101' '3F4040403F' '1F2040201F' '3F4038403F'
                     '6314081463' '0708700807' '6151494543' '007F414100' '0204081020' '0041417F00' '0402010204' '4040404040'
                     '0001020400' '2054545478' '7F48444438' '3844444420' '384444487F' '3854545418' '087E090102' '0C5252523E'
                     '7F08040478' '00447D4000' '2040443D00' '007F102844' '00417F4000' '7C04180478' '7C08040478' '3844444438'
                     '7C14141408' '081414187C' '7C08040408' '4854545420' '043F444020' '3C4040207C' '1C2040201C' '3C4030403C'
                     '4428102844' '0C5050503C' '4464544C44')
TEXT = 'Dr. BOICHOT and the Machine'


def glyph_rows(ch):
    """8 rows of a character, bit 7 = left; column 0 is empty."""
    cols = FONT[(ord(ch) - 32) * 5:][:5]
    return [sum(((c >> y) & 1) << (6 - x) for x, c in enumerate(cols)) for y in range(8)]


def tall_letter(ch):
    """2 tiles, one above the other: every row of the letter twice, white in the middle, darker at both ends, on black."""
    out = bytearray()
    for y in range(16):
        bits = glyph_rows(ch)[y // 2]
        shade = 2 if y < 2 or y > 11 else 1 if y < 4 or y > 9 else 0
        out += bytes(sum(((shade if bits >> x & 1 else 3) >> plane & 1) << x for x in range(8)) for plane in (0, 1))
    return bytes(out)


def title(size=(128, 112), shadow=True):
    """The picture of photo 1, as rows of pixels (0 white - 3 black). The hot spot is under the pointer, at cell (8, 7)."""
    w, h = size
    px = [[3 if x in (2, w - 3) and 2 <= y <= h - 3 or y in (2, h - 3) and 2 <= x <= w - 3 else 0 for x in range(w)] for y in range(h)]

    def text(s, y, zoom, col):
        x0 = (w - len(s) * 6 * zoom) // 2 - zoom
        for i, ch in enumerate(s):
            for r, bits in enumerate(glyph_rows(ch)):
                for c in range(8):
                    if bits >> (7 - c) & 1:
                        for dy in range(zoom):
                            for dx in range(zoom):
                                px[y + r * zoom + dy][x0 + (i * 6 + c) * zoom + dx] = col
    text('ACE DEMO', 14, 2, 3)
    text('RUN FROM THE SAVE', 36, 1, 2)
    text('PRESS A', 84, 2, 3)
    return px


def tiles(px):
    out = bytearray()
    for ty in range(0, len(px), 8):
        for tx in range(0, len(px[0]), 8):
            for y in range(8):
                row = px[ty + y][tx:tx + 8]
                out += bytes(sum((p >> b & 1) << (7 - i) for i, p in enumerate(row)) for b in (0, 1))
    return bytes(out)


def assemble(rgbds, scroll):
    scroll = scroll + ' ' * 12                         # the gap before the text comes round again
    used = sorted(set(scroll))
    with tempfile.TemporaryDirectory() as t:
        open(os.path.join(t, 'font.bin'), 'wb').write(b''.join(tall_letter(c) for c in used))
        open(os.path.join(t, 'text.bin'), 'wb').write(bytes(used.index(c) + 1 for c in scroll) + b'\0')
        exe = lambda n: os.path.join(rgbds, n) if rgbds else n
        subprocess.run([exe('rgbasm'), '-I', t, '-I', HERE, '-o', t + '/w.o', os.path.join(HERE, 'wave_demo.asm')], check=True)
        subprocess.run([exe('rgblink'), '-x', '-o', t + '/w.bin', t + '/w.o'], check=True)
        return open(t + '/w.bin', 'rb').read()


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--rgbds', default='')
    ap.add_argument('--text', default=TEXT, help='the scroll text (at most 35 different characters)')
    a = ap.parse_args()
    b = bytearray(open(a.base, 'rb').read())
    assert len(b) == 0x20000, 'not a 128 KiB save'
    code = assemble(a.rgbds, a.text)
    low, high = code[:0xF00], code[0x1000:]
    assert len(high) <= 0xF00
    s1, s5, s6 = (S.slot_base(n) for n in (1, 5, 6))
    pic = title()
    thumb = [[max(pic[8 + y * 3 + d][x * 4 + e] for d in range(3) for e in range(4)) for x in range(32)] for y in range(32)]
    b[s1:s1 + 0xE00] = tiles(pic)
    b[s1 + 0xE00:s1 + 0xF00] = tiles(thumb)
    b[s5:s5 + len(low)] = low
    b[s6:s6 + len(high)] = high
    for off in (GS.TAG, GS.ECHO): b[s5 + off + 9:s5 + off + 9 + len(ENTRY)] = ENTRY
    GS.resign_tag(b, s5)
    GS.set_vector(b, VECTOR)
    GS.set_hotspot(b, 1, effect=EFFECT, jump=4)      # jump = slot index 4 = slot 5: its load maps SRAM bank 3
    st = S.status(b)
    assert st['vector'] and all(all(t) for t in st['tags']), st
    open(a.out, 'wb').write(bytes(b))
    print('wrote', a.out)


if __name__ == '__main__':
    main()
