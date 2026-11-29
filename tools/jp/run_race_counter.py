#!/usr/bin/env python3
"""Does the RUN! RUN! RUN! race counter wRunRaceCounter ($D04F) survive leaving the mode, the other mini-games, a photo and a reset? (2026-11-29,
owner: "you can test that"; docs §16.17, the counter that makes every 4th race fast).

  tools/jp/run_race_counter.py UNLOCK_SAVE [--corpus unlock_runs/f1_organic/corpus.jsonl] [--report roms/jp_rev_a/experiments/run_race/race_counter.csv]

The counter is incremented once per race at the end of the countdown (09:6241-6245) and read at 09:6991; nothing in bank 9 clears it, and it
lies in the shared buffer $D000-$DFFF (wPhotoImage when a photo is loaded). Run in the core, keys only except where said: corpus entry 649
(unlocking save UNLOCK_SAVE + 9 key groups from the title: Space Fever II, the RUN! ship, character pick, race 1 loop 21:06) is replayed, then
  race      race 1 played (A every 2nd frame, Up every 40) to the result screen;
  leave     B now and then for 900 frames: the result screen, the main menu, the title scenes and back;
  arcade    from the main menu: Down, A = Space Fever II (07:02), then A every 100 frames until the next race loop 21:06 (race 2);
  photo     from the main menu after the race: Up to item 0, A = SHOOT, A presses to capture and save (the album table of SRAM checked), B back to
            the menu, then the arcade path again;
  view      from the main menu after the race: Left, A = the album, A, A = a photo shown (loaded through the $D000 buffer), B back, then the arcade path;
  soft      A+B+Select+Start held during the race (the soft reset of 00:0210, which clears $C000-$DFFF);
the counter is read at every mode:state change. Writes one row per scenario: steps with the value seen at each.
"""
import argparse, csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(); ap.add_argument('save'); ap.add_argument('--corpus', default='unlock_runs/f1_organic/corpus.jsonl')
ap.add_argument('--report', default=os.path.join(os.path.dirname(os.path.dirname(HERE)), 'roms', 'jp_rev_a', 'experiments', 'run_race', 'race_counter.csv')); a = ap.parse_args()
import lib; from lib import g
lib._SAVCACHE['unl_CE10238211'] = open(a.save, 'rb').read()
C = lib.Corpus(a.corpus); P = C.path(649)
def cnt(): return g.peek(0xD04F)
def cur(): return '%02X:%02X' % lib.cur()
def watch(keyfn, n, log, stop=None):
    last = None
    for f in range(n):
        g.keys(keyfn(f)); g.run(1); m = (cur(), cnt())
        if m != last: log.append('%s=%d' % m); last = m
        if stop and stop(): break
def race(log): watch(lambda f: (g.A if f % 2 == 0 else 0) | (g.UP if f % 40 == 0 else 0), 3000, log, stop=lambda: lib.cur() == (0x21, 0x0C))
def to_menu(log):
    watch(lambda f: g.B if f % 90 < 4 else 0, 1500, log, stop=lambda: lib.cur() in ((0, 1), (0, 3)))
    watch(lambda f: 0, 40, log)                       # the menu goes back to the title scenes after about 70 idle frames
def to_item0(log):
    for _ in range(8):
        if lib.cur() == (0, 1): break
        if lib.cur()[0] == 0x19: lib.act((g.A, 4, 60))
        else: lib.act((g.UP, 4, 40))
    log.append('%s=%d' % (cur(), cnt()))
def arcade(log):
    """main menu -> Space Fever II (Down, A) -> A now and then until the next race loop 21:06 (the corpus keys shoot the RUN! ship the same way)"""
    for _ in range(8):
        if lib.cur() == (0, 3): break
        if lib.cur()[0] == 0x19: lib.act((g.A, 4, 60))
        else: lib.act((g.DOWN, 4, 40))
    lib.act((g.A, 8, 160)); log.append('%s=%d' % (cur(), cnt()))
    watch(lambda f: g.A if f % 100 < 4 else 0, 6000, log, stop=lambda: lib.cur() == (0x21, 0x06))
    watch(lambda f: 0, 30, log)
rows = []
g.set_organic(1); C.replay(649); snap = g.snapshot(); start = cnt()
log = ['%s=%d' % (cur(), cnt())]; race(log); rows.append(['race', start, cnt(), ' '.join(log)])
log = []; to_menu(log); watch(lambda f: g.B if f % 90 < 4 else 0, 900, log); to_menu(log); log.append('%s=%d' % (cur(), cnt())); rows.append(['leave', rows[-1][2], cnt(), ' '.join(log)])
after_leave = g.snapshot()
log = []; arcade(log); rows.append(['arcade', rows[-1][2], cnt(), ' '.join(log)])
g.restore(after_leave); log = []; to_item0(log); n0 = bytes(g.sram()[0x11B2:0x11D0])
for k, w in [(g.A, 200), (g.A, 300), (g.A, 200), (g.A, 200), (g.A, 200), (g.A, 200)]: lib.act((k, 4, w)); log.append('%s=%d' % (cur(), cnt()))
saved = bytes(g.sram()[0x11B2:0x11D0]) != n0; log.append('photo_saved=%s' % saved)          # the unlocking save's album is full: the capture is made, the save refused
to_menu(log); before = rows[1][2]; arcade(log); rows.append(['photo', before, cnt(), ' '.join(log)])
g.restore(after_leave); log = []; to_item0(log)
for k, w in [(g.LEFT, 60), (g.A, 200), (g.A, 200), (g.A, 200), (g.B, 200), (g.B, 200)]: lib.act((k, 4, w)); log.append('%s=%d' % (cur(), cnt()))
to_menu(log); arcade(log); rows.append(['view', before, cnt(), ' '.join(log)])
g.restore(snap); log = []
watch(lambda f: (g.A | g.B | g.SELECT | g.START) if f >= 2 else (g.B | g.SELECT | g.START), 40, log); watch(lambda f: 0, 400, log)
rows.append(['soft', start, cnt(), ' '.join(log)])
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['scenario', 'counter_before', 'counter_after', 'mode_state=counter at each change']); w.writerows(rows)
for r in rows: print('%-7s %d -> %d   %s' % (r[0], r[1], r[2], r[3][:300]))
