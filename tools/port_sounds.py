#!/usr/bin/env python3
"""The sound-id table of another build, from the Japanese one and the bytes of the build's own ROM (docs §2.14).

  tools/port_sounds.py us|gold --rom ROM [--check]      writes (or compares) roms/<folder>/disasm/sound_names_<tag>.csv

An id keeps its Japanese name. The `sites` count and the first five request addresses are read again from the ROM: a site is an
`ld a, id` right before a call of a request routine (Snd_Sfx1 / 3 / 4, Snd_Music) or before a store into a request mailbox. The sound
lists cited as `list:BB:AAAA#n` and the bytes cited as `cov:org:BB:AAAA` are moved to this build (tools/port_addr.py), and each cited
list entry must hold the id: an entry that holds another id here is cited in the row of that id. A description that is not true of this build is replaced by the row of sound_desc_<tag>_hand.csv.
sites() is also what tools/check_repo_consistency.py compares the Japanese table with.
"""
import argparse, collections, csv, io, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
MAILBOX = {0xDD60: 'sfx1', 0xDD68: 'music', 0xDD70: 'sfx3', 0xDD78: 'sfx4'}     # the engine posts its follow-up effects into these too
HELPER = {'jp': {0x2A7C: 'sfx1', 0x2A80: 'sfx3', 0x2A84: 'sfx4', 0x2A88: 'music'},
          'us': {0x2B7E: 'sfx1', 0x2B82: 'sfx3', 0x2B86: 'sfx4', 0x2B8A: 'music'}}
HELPER['gold'] = HELPER['us']                                                   # Snd_Sfx1 / Snd_Sfx3 / Snd_Sfx4 / Snd_Music
def off(b, a): return a if b == 0 else b * 0x4000 + a - 0x4000
def sites(rom, tag):
    """{(channel, id): [(bank, address of the call or store)]}"""
    S = collections.defaultdict(list)
    for o in range(len(rom) - 5):
        if rom[o] != 0x3E: continue
        op = rom[o + 2]; w = rom[o + 3] | rom[o + 4] << 8
        if op in (0xCD, 0xC4, 0xCC, 0xD4, 0xDC) and w in HELPER[tag]: ch = HELPER[tag][w]
        elif op == 0xEA and w in MAILBOX: ch = MAILBOX[w]
        else: continue
        b, a = divmod(o + 2, 0x4000); S[(ch, '%02X' % rom[o + 1])].append((b, a + (0x4000 if b else 0)))
    return S
def port(tag, rom):
    import port_addr, const_names
    A = port_addr.Addr(tag); S = sites(rom, tag); D = os.path.join(A.dir, 'disasm'); JD = os.path.join(REPO, 'roms', 'jp_rev_a', 'disasm')
    hand = os.path.join(D, 'sound_desc_%s_hand.csv' % tag)
    H = {(r['channel'], r['id']): r['desc'] for r in csv.DictReader(open(hand, encoding='utf-8'))} if os.path.exists(hand) else {}
    rows = list(csv.DictReader(open(os.path.join(JD, 'sound_names_jp.csv'), encoding='utf-8'))); moved = []
    for r in rows:
        ss = sorted(S.get((r['channel'], r['id'].upper()), [])); ev = ['%02X:%04X' % x for x in ss[:5]]
        for e in r['evidence'].split():
            if re.fullmatch(r'[0-9A-F]{2}:[0-9A-F]{4}', e): continue
            m = re.fullmatch(r'(list|cov:org):([0-9A-F]{2}):([0-9A-F]{4})(#\d+)?', e)
            if m:
                b = int(m[2], 16); a = A.addr(b, int(m[3], 16))
                if a is None: raise SystemExit('%s: %s is not in this build' % (r['name'], e))
                e = '%s:%02X:%04X%s' % (m[1], b, a, m[4] or '')
                if m[1] == 'list':
                    o = off(b, a) + 2 * (int(m[4][1:]) - 1)
                    if rom[o] != int(r['id'], 16) or const_names.SNDCH_GROUP.get(rom[o + 1]) != r['channel']: moved.append((const_names.SNDCH_GROUP.get(rom[o + 1]), '%02X' % rom[o], e)); continue
            ev.append(e)
        r['was'] = r['sites']; r['sites'] = str(len(ss)); r['evidence'] = ' '.join(ev); r['desc'] = H.get((r['channel'], r['id']), A.text(r['desc'], None))
    for ch, i, e in moved: next(r for r in rows if (r['channel'], r['id'].upper()) == (ch, i))['evidence'] += ' ' + e
    return rows, os.path.join(D, 'sound_names_%s.csv' % tag)
def main():
    ap = argparse.ArgumentParser(); ap.add_argument('tag', choices=['us', 'gold']); ap.add_argument('--rom', required=True); ap.add_argument('--check', action='store_true'); a = ap.parse_args()
    rows, p = port(a.tag, open(a.rom, 'rb').read()); s = io.StringIO()
    w = csv.DictWriter(s, fieldnames=[k for k in rows[0] if k != 'was'], extrasaction='ignore', lineterminator='\n'); w.writeheader(); w.writerows(rows)
    diff = ['%s %s -> %s' % (r['name'], r['was'], r['sites']) for r in rows if r['was'] != r['sites']]
    if a.check:
        if open(p, encoding='utf-8', newline='').read() != s.getvalue(): sys.exit('%s is stale: run tools/port_sounds.py %s --rom ROM' % (os.path.relpath(p, REPO), a.tag))
    else: open(p, 'w', encoding='utf-8', newline='').write(s.getvalue())
    print('port_sounds %s: %d ids, %d request sites; site count other than the Japanese one: %s' % (a.tag, len(rows), sum(int(r['sites']) for r in rows), ', '.join(diff)))
if __name__ == '__main__': main()
