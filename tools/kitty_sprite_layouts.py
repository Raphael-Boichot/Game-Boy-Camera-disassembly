#!/usr/bin/env python3
"""Hello Kitty ROM: the sprite layouts of bank $03 that no run read, the object scripts that show them, and why nothing starts them.

  tools/kitty_sprite_layouts.py ROM [--check]        (--check: compare with the committed CSV, write nothing)

Obj_DrawSprite (00:219C) reads a layout as 4-byte entries {dy, dx, tile, attributes} up to the entry whose attribute byte has bit 0 set.
Bank $03 is cut into layouts by that rule up to the zero padding (03:74A4 to the end). A layout is never read when none of its bytes is
read in any run (every trace/cov_kitty_*.npz). GROUPS holds the verdict of each never-read layout, read from the code by hand: the
script of bank $02 that shows it and the reason why nothing starts this script. The tool verifies what can be computed:
  - every never-read layout belongs to one group, and every layout of a group is never read;
  - each script of a group shows layouts of its group (the word of the layout is inside the script);
  - no traced instruction loads the address of a script or of a layout of a group (`ld bc / de / hl, nn`), except the sites named in
    the group, and no word read in the runs equals the address of a script, except the reviewed value matches of COINCIDENCE.
No code computes a script address (every caller of Object_Create, Object_CreateWithParam and Call_000_2205 takes an immediate or a
table word), so a script that no word names has no caller. Writes roms/hello_kitty/assets/sprite_layouts_unread_kitty.csv.
"""
import argparse, csv, glob, io, json, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
OUT = os.path.join(KD, 'assets', 'sprite_layouts_unread_kitty.csv')
PAD = 0x74A4
# (first layout, last layout, scripts of bank $02 that show them, verdict)
GROWS = 'the scripts 02:4954-4A33 but 02:49B4 and 02:4A14 have no caller: a prompt that grows in steps (A record, B stop)'
GROUPS = [
    (0x4000, 0x40F0, (), 'no script and no code names them: leftovers at the head of the bank'),
    (0x4898, 0x4898, (), 'no script and no code names it'),
    (0x5160, 0x51B0, (0x4334,), 'script 02:4334 has no caller'),
    (0x5208, 0x522C, (0x4370,), 'third cursor of the lens frames (record 02:5F79): TakePhotos_PlaceFrameObjects creates it only for a third position, and the 20 records of 05:4E10 all hold $FF there'),
    (0x5310, 0x5310, (), 'no script and no code names it'),
    (0x5BF0, 0x5D1C, (0x4578, 0x459C), 'started only by the object code Leftover_02_6E95, which has no caller'),
    (0x633C, 0x635C, (0x7767,), 'a third reaction of Kitty after the fruit game: the two comparisons of PrintGame_ShowResult both jump to 02:77D4 (script 02:7753), and the code that returns this script (02:77D9) is never reached'),
    (0x6524, 0x67A4, (0x4728, 0x4740, 0x4758, 0x4760, 0x4768, 0x4770), 'the scripts 02:4728-477B have no caller'),
    (0x6C24, 0x6C24, (0x47D4, 0x47E4), 'the scripts 02:47D4 and 02:47E4 have no caller'),
    (0x6EB8, 0x6ED8, (0x4894,), 'script 02:4894 has no caller'),
    (0x6FB4, 0x7118, (0x48EC, 0x48F4, 0x48FC, 0x4904, 0x490C), 'the scripts 02:48EC-494B have no caller'),
    (0x7188, 0x72C0, (0x4954,), GROWS),
    (0x72E4, 0x73A0, (0x4954,), GROWS),
    (0x73C4, 0x73F8, (0x4954,), GROWS),
]
# words equal to a script address that are something else, each read by hand: site -> what the bytes are
COINCIDENCE = {
    '07:4A01': 'far call of 06:4894 (SlideShow_SetInterval)', '05:41DC': 'far call of 04:4A2C',
    '06:4840': 'local table of bank $06', '06:4887': 'local table of bank $06', '06:4926': 'local table of bank $06',
    '00:2A81': 'badge copy record', '00:2A87': 'badge copy record', '00:1D41': 'position argument of an object script', '00:3C76': 'pixel-pair table',
    **{'07:%04X' % x: 'layout of bank $03 (puzzle pieces, drawn directly)' for x in (0x5801, 0x5803, 0x580B, 0x5813, 0x5815, 0x5817)},
}

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--check', action='store_true'); a = ap.parse_args()
    R = open(a.rom, 'rb').read(); bad = []
    def off(b, ad): return ad if b == 0 else b * 0x4000 + ad - 0x4000
    def site(o): return '%02X:%04X' % (o >> 14, o if o < 0x4000 else 0x4000 + (o & 0x3FFF))
    def word(o): return R[o] | R[o + 1] << 8
    rd = np.zeros(len(R), bool)
    for f in sorted(glob.glob(os.path.join(KD, 'trace', 'cov_kitty_*.npz'))): rd |= np.load(f)['dr'] > 0
    insn = {off(int(k[:2], 16), int(k[3:], 16)): n for k, n in json.load(open(os.path.join(KD, 'trace', 'trace_kitty.json')))['code'].items()}
    inside = {o + i for o, n in insn.items() for i in range(n)}
    if any(R[off(3, PAD):off(4, 0x4000)]): bad.append('03:%04X to the end of the bank is not all zero' % PAD)
    lay = []; ad = 0x4000
    while ad < PAD:
        n = 1
        while not R[off(3, ad) + 4 * n - 1] & 1: n += 1
        lay.append((ad, n)); ad += 4 * n
    rows = []; total = 0
    def group(ad): return next((g for g in GROUPS if g[0] <= ad <= g[1]), None)
    for ad, n in lay:
        read = rd[off(3, ad):off(3, ad) + 4 * n].any(); g = group(ad)
        if read and g: bad.append('03:%04X is read in the runs but stands in a group' % ad)
        if read: continue
        total += 4 * n
        if not g: bad.append('03:%04X is never read and has no verdict' % ad); continue
        named = [o for o in range(off(2, 0x4000), off(3, 0x4000) - 3) if word(o + 2) == ad and 0x8000 < word(o) < 0x8200]   # wait N frames, layout
        if bool(named) != bool(g[2]): bad.append('03:%04X: the show commands %s do not agree with its group' % (ad, ' '.join(map(site, named))))
        rows.append(['03:%04X' % ad, n, 4 * n, ' '.join(site(o) for o in named), g[3]])
    starts = {s for g in GROUPS for s in g[2]}
    # the short scripts of one layout each: every start is a show command, up to the next group
    for lo, hi in ((0x48EC, 0x494C), (0x4954, 0x4A34)):
        starts.update(ad for ad in range(lo, hi) if 0x8000 < word(off(2, ad)) < 0x8200 and 0x4000 <= word(off(2, ad) + 2) < PAD)
    starts -= {0x49B4, 0x4A14}                          # read in the runs: their two layouts are not in the list
    for o in range(off(8, 0x4000) - 1):
        if o >> 14 == 3: continue                       # bank $03 holds only layouts: no pointer
        if word(o) not in starts or site(o) in COINCIDENCE: continue
        ld = o - 1 in insn and insn[o - 1] == 3 and R[o - 1] in (0x01, 0x11, 0x21)
        if ld or (rd[o] and o not in inside): bad.append('%s names the script 02:%04X' % (site(o), word(o)))
    out = io.StringIO(); w = csv.writer(out, lineterminator='\n'); w.writerow(['layout', 'entries', 'bytes', 'shown_by', 'verdict']); w.writerows(rows)
    print('kitty_sprite_layouts: %d layouts, %d never read (%d bytes), %d of them shown by a script' % (len(lay), len(rows), total, sum(1 for r in rows if r[3])))
    if a.check:
        if open(OUT, encoding='utf-8', newline='').read() != out.getvalue(): bad.append('%s is stale' % os.path.relpath(OUT, REPO))
    else: open(OUT, 'w', encoding='utf-8', newline='').write(out.getvalue())
    for b in bad: print('  FAIL', b)
    return 1 if bad else 0

if __name__ == '__main__': sys.exit(main())
