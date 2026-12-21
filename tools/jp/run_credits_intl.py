#!/usr/bin/env python3
"""The international ROM: RUN! RUN! RUN! opened, raced and timed, then the credits its record opens, by keys only, in the core and in BGB (docs §16.18).

  tools/jp/run_credits_intl.py gbcam_us.gb OUTDIR [--rates 2,6,7,8,9,12]

Three sessions, each from power-on with the save that the game wrote in the one before (first: a new camera made in the core, link_host.new_camera):
  1. Space Fever II, played by the bot of sf2_play.py to 2,000 points; the ship is lost and the dialog is left with B, so the best score is saved.
  2. Space Fever II again: the third target of the menu wave (now in reach) is shot, a runner picked, and the race run with A every k-th frame.
  3. USER, CREDITS.
BGB repeats the keys of every session. For each k: the time shown, the record $DAA7:$DAA6 (nine's complement), the states of mode $08 that the credits
visit, in both. The real credits are the states 08:13-08:15. Writes run_credits_intl.csv and a BGB picture of each credits screen."""
import argparse, collections, csv, os, random, shutil, sys, concurrent.futures as cf, subprocess
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.dirname(HERE)]
ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument('rom'); ap.add_argument('out'); ap.add_argument('--rates', default='2,6,7,8,9,12'); a = ap.parse_args()
os.environ['GBCAM_ROM'] = os.path.abspath(a.rom); os.makedirs(a.out, exist_ok=True); import lib, bgb_run; from lib import g; from link_host import new_camera
src = open(os.path.join(HERE, 'sf2_play.py')).read(); ns = dict(collections=collections); exec(src[src.index('def u8('):src.index('def rle(')], ns); Bot = ns['Bot']
BITS = {g.RIGHT: 16, g.LEFT: 32, g.UP: 64, g.DOWN: 128, g.A: 1, g.B: 2, g.SELECT: 4, g.START: 8}
class Session:
    """keys played in the core, with the BGB demo of the same keys (one byte a V-Blank)"""
    def __init__(s, sav): s.sav = sav; s.dem = bytearray(1); s.seen = []; g.set_organic(1); g.reset(sav); s.run(0, 500)
    def run(s, k, n):
        for _ in range(n):
            v = g.L.gb_vblanks(); g.keys(k); g.run(1); s.dem += bytes([sum(x for m, x in BITS.items() if k & m)]) * (g.L.gb_vblanks() - v); c = lib.cur()
            if not s.seen or s.seen[-1] != c: s.seen.append(c)
    def tap(s, k, w): s.run(k, 4); s.run(0, w)
    def until(s, f, lim, k=0):
        for _ in range(lim):
            if f(): return True
            s.run(k, 1)
        return False
    def snap(s): return g.snapshot(), len(s.dem), len(s.seen)
    def back(s, t): g.restore(t[0]); del s.dem[t[1]:]; del s.seen[t[2]:]
def bgb(name, ses):
    p = os.path.join(a.out, name); d = '/home/claude/bgbrc_' + name; shutil.rmtree(d, ignore_errors=True); shutil.copytree('/home/claude/bgbx', d); open(p + '_in.sav', 'wb').write(ses.sav); open(p + '.dem', 'wb').write(bytes(ses.dem))
    code = 'import sys,json; sys.path.insert(0,%r); import bgb_run; r=bgb_run.run(%r,%r,%r,[],demo=open(%r,"rb").read(),timeout=1500); w=r["st"]["WRAM"]; print(json.dumps(dict(end="%%02X:%%02X"%%(r["mode"],r["state"]),rec="%%02X%%02X"%%(w[0x1AA7],w[0x1AA6]),best=w[0x1AA0:0x1AA4][::-1].hex(),time=w[0x1027:0x102A][::-1].hex())))' % (HERE, a.rom, p + '_in.sav', p, p + '.dem')
    import json; o = subprocess.run([sys.executable, '-c', code], env=dict(os.environ, BGB_DIR=d, BGB_WP='D5CF//w/STATE %(d5ce)% %(d5cf)%'), capture_output=True, text=True); r = json.loads(o.stdout.strip().splitlines()[-1])
    L = [l.split()[1:3] for l in open(os.path.join(d, 'debugmsg.txt'), errors='replace') if l.startswith('STATE')]; r['states'] = [(int(x, 16), int(y, 16)) for x, y in L + [r['end'].split(':')]]; shutil.rmtree(d); return r   # the state left at each change, and the last one
def bcd4(ad): return '%02x%02x%02x%02x' % tuple(g.peek(ad + 3 - i) for i in range(4))
MENU = [(g.A, 300), (g.DOWN, 150), (g.A, 60)]
# 1. two thousand points
p = os.path.join(a.out, 'camera.sav'); new_camera(a.rom, p, 1); s1 = Session(open(p, 'rb').read())
for k, w in MENU: s1.tap(k, w)
assert lib.cur()[0] == 7, lib.cur()
b = Bot(g, lib); rng = random.Random(1); snaps = []; f = fails = noise = nm = 0
while bcd4(0xD868) < '00002000':
    if f % 20 == 0: snaps.append(s1.snap())
    if noise:
        if f % 6 == 0: nm = rng.choice((0, g.LEFT, g.RIGHT))
        b.observe(); key = nm | (g.A if rng.random() < .1 else 0); noise -= 1
    else: key = b.choose()
    s1.run(key, 1); f += 1
    if g.peek(0xD88D) == 1 or lib.cur()[0] != 7 or lib.cur()[1] in (3, 4): fails += 1; j = min(len(snaps) - 1, 1 + fails % 7); del snaps[len(snaps) - j:]; s1.back(snaps.pop()); noise = rng.choice((20, 40, 60)); b = Bot(g, lib)
assert s1.until(lambda: lib.cur()[1] == 3, 6000); s1.run(0, 100); s1.tap(g.B, 300); sav1 = bytes(g.sram()); open(os.path.join(a.out, 'sav1'), 'wb').write(sav1); print('session 1: best', bcd4(0xDAA0), 'state %02X:%02X' % lib.cur(), 'roll-backs', fails, flush=True)
# 2. the race
def race(k):
    s = Session(sav1)
    for x, w in MENU: s.tap(x, w)
    for _ in range(3000):                                        # the third target of the menu wave: under it, then fire
        if lib.cur()[0] != 7 or lib.cur()[1] == 7: break
        ex, ey, es = g.peek(0xD837), g.peek(0xD83A), g.peek(0xD84C); px = g.peek(0xD819); key = 0
        if es == 0 and 4 < ey < 0x80: key = g.LEFT if ex < px - 3 else g.RIGHT if ex > px + 3 else (g.A if _ % 2 == 0 else 0)
        s.run(key, 1)
    if not s.until(lambda: lib.cur() == (0x21, 1), 1500): return None, 'no race: %02X:%02X' % lib.cur()
    s.run(0, 100); s.tap(g.A, 60); s.until(lambda: lib.cur() == (0x21, 6), 3000); n = 0
    while lib.cur()[1] in (6, 7, 0x0B) and n < 6000: s.run(g.A if n % k == 0 else 0, 1); n += 1
    s.run(0, 200); t = '%02x%02x%02x' % (g.peek(0xD029), g.peek(0xD028), g.peek(0xD027)); return s, t
jobs = {}; rows = []
for k in [int(x) for x in a.rates.split(',')]:
    s, t = race(k)
    if s is None: print(k, t); continue
    rec = '%02X%02X' % (g.peek(0xDAA7), g.peek(0xDAA6)); sav2 = bytes(g.sram()); srec = '%02X%02X' % (sav2[0x10CC], sav2[0x10CB]); c = Session(sav2)
    for x, w in [(g.A, 300), (g.START, 200), (g.RIGHT, 60), (g.RIGHT, 60), (g.RIGHT, 60), (g.A, 2400)]: c.tap(x, w)
    st = sorted({y for x, y in c.seen if x == 8 and y >= 0x10}); jobs[k] = (s, c); rows.append(dict(k=k, core_time=t, core_record=rec, core_saved=srec, core_credits=' '.join('%02X' % y for y in st))); print(rows[-1], flush=True)
with cf.ThreadPoolExecutor(3) as ex:
    f0 = ex.submit(bgb, 'score', s1); fs = {k: (ex.submit(bgb, 'race%d' % k, s), ex.submit(bgb, 'credits%d' % k, c)) for k, (s, c) in jobs.items()}; r = f0.result(); print('BGB session 1: best', r['best'], r['end'])
    for x in rows:
        q, c = (y.result() for y in fs[x['k']]); x.update(bgb_time=q['time'], bgb_record=q['rec'], bgb_credits=' '.join('%02X' % y for y in sorted({y for m, y in c['states'] if m == 8 and y >= 0x10})))
        x['same'] = 'yes' if (x['core_time'], x['core_record'], x['core_credits']) == (x['bgb_time'], x['bgb_record'], x['bgb_credits']) else 'NO'; print(x, flush=True)
with open(os.path.join(a.out, 'run_credits_intl.csv'), 'w', newline='') as fh: w = csv.DictWriter(fh, list(rows[0]), lineterminator='\n'); w.writeheader(); w.writerows(rows)
