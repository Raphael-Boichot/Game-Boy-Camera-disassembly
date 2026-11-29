#!/usr/bin/env python3
"""Write out-of-range values into a camera save while keeping it valid (Magic + checksums), so that the ROM trusts them.

  glitch_save.py IN.sav OUT.sav border VALUE [--slots 1-30]   # photo tag byte F54 (+ echo FB0) = VALUE in each listed slot
  glitch_save.py IN.sav OUT.sav check                          # print the validity of every protected block

Only the photo tags are touched here (primary F00-F5B and echo F5C-FB7 of a 4 KB slot, both re-checksummed with the
ROM's rule, tools/sram_analyze.py ck). Physical slot n (1-30) starts at $2000 + (n-1) * $1000; which photo index it holds
is the vector at $11B2, so patching every slot covers every photo whatever the order.
"""
import argparse, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import sram_analyze as S

TAG, ECHO, TAGLEN = 0xF00, 0xF5C, 0x5A


def resign_tag(b, base):
    for off in (TAG, ECHO):
        o = base + off
        b[o + TAGLEN:o + TAGLEN + 2] = S.ck(b, o, TAGLEN)
        assert S.blk_ok(b, o, TAGLEN), hex(o)


def set_tag_byte(b, slot, field, value):
    base = S.slot_base(slot)
    b[base + TAG + field] = value
    b[base + ECHO + field] = value
    resign_tag(b, base)


def slots(spec):
    out = []
    for part in spec.split(','):
        lo, _, hi = part.partition('-')
        out += range(int(lo), int(hi or lo) + 1)
    return out


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('inp'); ap.add_argument('out'); ap.add_argument('what', choices=['border', 'check'])
    ap.add_argument('value', nargs='?', type=lambda s: int(s, 0)); ap.add_argument('--slots', default='1-30')
    a = ap.parse_args()
    b = bytearray(open(a.inp, 'rb').read())
    if a.what == 'border':
        for n in slots(a.slots):
            set_tag_byte(b, n, 0x54, a.value)
        open(a.out, 'wb').write(bytes(b))
    st = S.status(b)
    bad = [i + 1 for i, t in enumerate(st['tags']) if t != (True, True)]
    print('settings', st['settings'], 'vector', st['vector'], 'owner', st['owner'], 'tags not valid:', bad or 'none')
