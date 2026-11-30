#!/usr/bin/env python3
"""A Game Genie code that puts the unused 8th wild frame back in the picker (international and Gold ROMs; owner's note, 2026-11-29).

  tools/jp/wild_frame8_gg.py ROM [--shot OUT.png]

WildFramePicker_ReadKeys (08:5325) takes its page count from `ld c,$06` and, when wCoroFlag ($D582) is 1, `ld c,$07` at 08:5331
(the byte $07 at 08:5332); this build sets wCoroFlag to 1 at every start (08:72FF), so the picker wraps after page 6 and page 7
(33:6800, the Super Mario World frame without its TM mark, tools/jp/wild_frame_unused.py) is never offered, though
WildFrame_PageSrcTbl (08:5510) lists it. The patch is that one byte, $07 -> $08: Game Genie 083-32A-FA6 (digits 1-2 = the new value
$08, 3-6 = the address 5332 with its first digit xor $F, 7 and 9 = the old value $07 xor $BA rotated left by 2 = $F6, so the code
only acts where bank 8 is mapped: no other bank holds $07 at $5332 in either ROM; the 8th digit is not part of either, as in the codes
of the README). Not tried on a Game Genie.
Check in the core, keys only: a five-photo save made by keys (as tools/jp/bgb_print_options.py makes it), the album, photo 1, its
menu, the print screen 1C:03, Select, Down, Right, A = the wild-frame picker (1C:0D), then Right eight times; the page byte $D5FF
is read after each press, and the bytes of page 7 (33:6800) read by the CPU are counted; unpatched, then patched. --shot: the same
key path in BGB on the patched ROM and the five-photo save, its end screen (page 7) saved as the picture.
"""
import argparse, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--shot', help='a picture of page 7 in the patched ROM, taken in BGB (the core does not draw the mid-frame tile-data switch of the picker)'); a = ap.parse_args()
os.environ['GBCAM_ROM'] = os.path.abspath(a.rom)
import lib; from lib import g
KEY = dict(Right=g.RIGHT, Left=g.LEFT, Up=g.UP, Down=g.DOWN, A=g.A, B=g.B, Select=g.SELECT, Start=g.START)
# the album path and the five-photo save of tools/jp/bgb_print_options.py (copied: that tool parses its own arguments at import), for this ROM's menu
ALBUM = [('A', 4, 200), ('Right', 4, 60), ('A', 4, 200), ('A', 4, 120), ('A', 4, 120), ('A', 4, 120), ('Up', 4, 60), ('A', 4, 200)]   # title -> main menu, Right = VIEW (the Japanese path of bgb_print_options.py has Left) -> album -> photo 1 -> menu -> 1C:03
def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)
def make_photos5():
    g.set_organic(1); g.reset(factory_sram()); g.L.gb_attach_printer(0); g.run(500)
    def tap(k, w): g.keys(KEY[k]); g.run(4); g.keys(0); g.run(w)
    for k, w in [('A', 300), ('A', 200), ('A', 300)] + [('A', 200)] * 12 + [('B', 60), ('B', 200), ('B', 200)]: tap(k, w)
    for _ in range(8):                                      # with the sensor model a capture takes longer: back to the main menu by B
        if lib.cur() == (0, 1): break
        tap('B', 200)
    s = bytes(g.sram()); assert lib.cur() == (0, 1) and s[0x11B2:0x11B7] == bytes(range(5)), (lib.cur(), s[0x11B2:0x11BC].hex())
    return s
ROM = bytearray(open(a.rom, 'rb').read()); OFF = 8 * 0x4000 + 0x1332
assert ROM[OFF] == 0x07 and ROM[OFF - 1] == 0x0E, 'not the international / Gold page count at 08:5331'
assert [b for b in range(1, len(ROM) // 0x4000) if ROM[b * 0x4000 + 0x1332] == 0x07] == [8], 'another bank holds $07 at $5332'
def o(b, ad): return b * 0x4000 + ad - 0x4000
def run(patched):
    if patched:
        p = os.path.join(os.environ.get('TMPDIR', '/tmp'), 'wild8_patched.gb'); r = bytearray(ROM); r[OFF] = 0x08; open(p, 'wb').write(r); g.load_rom(p)
    else: g.load_rom(a.rom)
    global SAV5
    sav = SAV5 = make_photos5(); g.set_organic(1); g.reset(sav); g.L.gb_attach_printer(1); g.run(500)
    def tap(k, hold, w): g.keys(KEY[k]); g.run(hold); g.keys(0); g.run(w)
    for k, h, w in ALBUM + [('Select', 4, 60), ('Down', 4, 60), ('Right', 4, 30), ('A', 4, 200)]: tap(k, h, w)
    assert lib.cur() == (0x1C, 0x0D), ('not the wild-frame picker', lib.cur())
    g.L.gb_cov_clear(); pages = [g.peek(0xD5FF)]; shot = None
    for _ in range(8):
        tap('Right', 4, 60); pages.append(g.peek(0xD5FF))
        if pages[-1] == 7 and shot is None: g.run(60); shot = lib.R.screen(g)
    dr = g.cov_dread(); read7 = int((dr[o(0x33, 0x6800):o(0x33, 0x6800) + 0x1180] != 0).sum())
    return pages, read7, shot
for patched in (False, True):
    pages, read7, shot = run(patched)
    print('%-9s pages after each Right: %s; bytes of page 7 (33:6800) read: %d' % ('patched' if patched else 'unpatched', ' '.join(map(str, pages)), read7))
    if patched and a.shot:                    # the picture from BGB (2026-11-30: the core's picture lacked the STAT split of the picker, docs §2)
        import bgb_run, menu_screen_gif as M
        from PIL import Image
        d = os.path.join(os.environ.get('TMPDIR', '/tmp'), 'wild8_bgb'); os.makedirs(d, exist_ok=True)
        sv = os.path.join(d, 'photos5.sav'); open(sv, 'wb').write(SAV5)
        p = os.path.join(d, 'wild8_patched.gb'); r = bytearray(ROM); r[OFF] = 0x08; open(p, 'wb').write(r)
        seq = [('-', 1, 250)] + ALBUM + [('Select', 4, 60), ('Down', 4, 60), ('Right', 4, 30), ('A', 4, 200)] + [('Right', 4, 60)] * pages.index(7) + [('-', 1, 120)]
        res = bgb_run.run(p, sv, os.path.join(d, 'page7'), seq, free=60)
        page = res['st']['WRAM'][0x15FF] if res.get('st') else None
        img = (255 - M.shot(res['shot']).astype('uint8') * 85).astype('uint8')
        Image.fromarray(img).resize((480, 432), Image.NEAREST).save(a.shot)
        print('BGB: end %s:%s, page byte %s; screen of page 7 -> %s' % (res['mode'], res['state'], page, a.shot))
