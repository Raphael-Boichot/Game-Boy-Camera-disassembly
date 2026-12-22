#!/usr/bin/env python3
"""Hello Kitty ROM: who asks for each sound of the driver, and which sounds nothing asks for.

  tools/kitty_sound_requests.py ROM [--check]        (--check: compare with the committed CSV, write nothing)

The driver of bank $0F has one table per channel: 62 effects on channel 1, 10 on channel 3, 18 on channel 4, 47 songs. A sound is asked
for in one of these ways, all searched here:
  - code: `ld a, id` stored in a mailbox (disasm/sound_names_kitty.csv), or `ld hl, {id, channel}` before Obj_Sound;
  - an object script: the command Sound, or SetDC61 / SetDC63 / SetDC65, which set the sounds of a cursor (move, accept, refuse);
  - a slot script of bank $01: ScriptCmd_Sound;
  - a key prompt: the pairs {id, channel + 1} of A, B and Start in the 11 records that the table 06:5F7F points to;
  - Mode14_State00: one of 4 songs at random (the table at the end of Mode14_State01_Tbl420D);
  - the driver itself: two effects of channel 4 are started by the step handlers of two effects of channel 1 (CHAINED).
A sound counts as played when a run read its word in the table of its channel (every trace/cov_kitty_*.npz).
Writes roms/hello_kitty/assets/sound_requests_kitty.csv: channel, id, played, verdict, requested_by, jp_name (the same id in the
Japanese ROM, disasm/sound_names_jp.csv: a hint on what an unused effect was for; the songs of the two ROMs differ, so none is given).
"""
import argparse, bisect, collections, csv, glob, io, json, os, re, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
OUT = os.path.join(KD, 'assets', 'sound_requests_kitty.csv')
CHANNELS = ('sfx1', 'music', 'sfx3', 'sfx4')                                          # the channel byte of the requests
TABLES = {'sfx1': (0x41C9, 62), 'music': (0x572F, 47), 'sfx3': (0x42C1, 10), 'sfx4': (0x42E9, 18)}   # bank $0F: init table, sounds
SCRIPT_COMMANDS = {'ObjCmd_Sound': 'sound', 'ObjCmd_SetDC61': 'cursor move', 'ObjCmd_SetDC63': 'accept', 'ObjCmd_SetDC65': 'refuse', 'ScriptCmd_Sound': 'sound'}
CHAINED = {('sfx4', 0x03): ('sfx1', 0x26), ('sfx4', 0x06): ('sfx1', 0x3B)}
SONG_LIMIT = 0x30                                                                     # Snd_RequestSong (0F:5320) ignores the ids from here on ($3F, $FF)
PROMPTS, NPROMPTS = 0x5F7F, 11
TUNES = 0x263                                                                         # offset of the random songs in their table

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--check', action='store_true'); a = ap.parse_args()
    R = open(a.rom, 'rb').read(); bad = []
    def off(b, ad): return ad if b == 0 else b * 0x4000 + ad - 0x4000
    def site(o): return '%02X:%04X' % (o >> 14, o if o < 0x4000 else 0x4000 + (o & 0x3FFF))
    names = [(off(int(r['bank'], 16), int(r['addr'], 16)), r['name']) for r in csv.DictReader(open(os.path.join(KD, 'disasm', 'sym_names_kitty.csv'), encoding='utf-8'))]
    names.sort(); at = [o for o, _ in names]; where = {n: o for o, n in names}
    def owner(o): return names[bisect.bisect_right(at, o) - 1][1]
    rd = np.zeros(len(R), bool)
    for f in sorted(glob.glob(os.path.join(KD, 'trace', 'cov_kitty_*.npz'))): rd |= np.load(f)['dr'] > 0
    insn = {off(int(k[:2], 16), int(k[3:], 16)): n for k, n in json.load(open(os.path.join(KD, 'trace', 'trace_kitty.json')))['code'].items()}
    code = {o + i for o, n in insn.items() for i in range(n)}
    asked = collections.defaultdict(list)
    def ask(ch, i, text):
        if i and text not in asked[(ch, i)]: asked[(ch, i)].append(text)
    for r in csv.DictReader(open(os.path.join(KD, 'disasm', 'sound_names_kitty.csv'), encoding='utf-8')):
        i = int(r['id'], 16); sites = r['evidence'].split('|')[0].strip()
        if r['channel'] == 'music' and i >= SONG_LIMIT: continue
        if (r['channel'], i) in CHAINED and all(x.startswith('0F:') for x in sites.split()): continue      # the driver's own step handlers
        ask(r['channel'], i, 'code ' + sites)
    for name, what in SCRIPT_COMMANDS.items():
        cmd = where[name]; banks = (1,) if name == 'ScriptCmd_Sound' else (0, 2)
        ad = cmd if cmd < 0x4000 else 0x4000 + (cmd & 0x3FFF); pat = bytes((ad & 255, ad >> 8))
        for b in banks:
            o = R.find(pat, b * 0x4000, (b + 1) * 0x4000)
            while o >= 0:
                if o not in code and R[o + 3] < 4: ask(CHANNELS[R[o + 3]], R[o + 2], '%s %s %s' % (what, site(o), owner(o)))
                o = R.find(pat, o + 1, (b + 1) * 0x4000)
    for p in range(NPROMPTS):
        t = off(6, PROMPTS) + 2 * p; q = off(6, R[t] | R[t + 1] << 8)
        for k, key in enumerate(('A', 'B', 'Start')):
            i, c = R[q + 2 * k], R[q + 2 * k + 1]
            if i and 1 <= c <= 4: ask(CHANNELS[c - 1], i, 'key prompt %d, %s (%s)' % (p, key, site(q + 2 * k)))
    t = where['Mode14_State01_Tbl420D'] + TUNES
    for k in range(4): ask('music', R[t + 2 * k], 'Mode14_State00, one of 4 at random (%s)' % site(t + 2 * k))
    call = where['Obj_Sound']
    for o in sorted(insn):
        if R[o] == 0xCD and (R[o + 1] | R[o + 2] << 8) == call and R[o - 3] == 0x21 and R[o - 1] < 0x80:
            h = R[o - 2] | R[o - 1] << 8; q = h if h < 0x4000 else off(o >> 14, h); ask(CHANNELS[R[q + 1] & 3], R[q], 'code %s' % site(o))
    jp = {(r['channel'], int(r['id'], 16)): r['name'] for r in csv.DictReader(open(os.path.join(REPO, 'roms', 'jp_rev_a', 'disasm', 'sound_names_jp.csv'), encoding='utf-8')) if r['channel'] != 'music'}
    rows = []; count = collections.Counter()
    for ch, (tab, n) in TABLES.items():
        for i in range(1, n + 1):
            by = asked.get((ch, i), []); played = bool(rd[off(15, tab) + 2 * (i - 1)])
            if by: verdict = 'requested'
            elif (ch, i) in CHAINED: verdict = 'chained'; by = ['the step handler of %s $%02X, which nothing asks for' % CHAINED[(ch, i)]]
            else: verdict = 'nothing asks for it'
            if played and verdict != 'requested': bad.append('%s $%02X is played in the runs but no request was found' % (ch, i))
            count[(ch, verdict)] += 1; count[(ch, 'played')] += played
            rows.append([ch, '%02X' % i, 'yes' if played else 'no', verdict, '; '.join(by[:6]) + ('; ...' if len(by) > 6 else ''), jp.get((ch, i), '')])
        bad += ['%s $%02X is outside the table' % k for k in asked if k[0] == ch and k[1] > n]
    out = io.StringIO(); w = csv.writer(out, lineterminator='\n'); w.writerow(['channel', 'id', 'played', 'verdict', 'requested_by', 'jp_name']); w.writerows(rows)
    print('kitty_sound_requests: ' + '; '.join('%s %d sounds, %d requested, %d played, %d chained only, %d asked for by nothing' % (ch, n, count[(ch, 'requested')], count[(ch, 'played')], count[(ch, 'chained')], count[(ch, 'nothing asks for it')]) for ch, (_, n) in TABLES.items()))
    if a.check:
        if open(OUT, encoding='utf-8', newline='').read() != out.getvalue(): bad.append('%s is stale' % os.path.relpath(OUT, REPO))
    else: open(OUT, 'w', encoding='utf-8', newline='').write(out.getvalue())
    for b in bad: print('  FAIL', b)
    return 1 if bad else 0

if __name__ == '__main__': sys.exit(main())
