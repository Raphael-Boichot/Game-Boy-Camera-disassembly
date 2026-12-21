#!/usr/bin/env python3
"""Space Fever II played to its third boss with a Game Face, from power-on and by keys only, in the core and then in BGB (docs §16.18).

  tools/jp/sf2_gameface.py ROM.gb OUTDIR search     the bot of sf2_play.py plays in the core until the third boss is destroyed -> sf2_gameface_keys.json
  tools/jp/sf2_gameface.py ROM.gb OUTDIR bgb        BGB plays the same keys -> sf2_gameface_bgb.json, two pictures of the third boss

The camera is a new one made in the core (link_host.new_camera), with no Game Face. Keys then shoot one (SHOOT > MAGIC > GAME FACE, flag SRAM $10D1); this
first session is played in the core, because its live view waits for the sensor. The camera is switched on again with the save that the game wrote, and
enters PLAY: this second session is the one that BGB repeats. No memory is written by the script. --no-face leaves the Game Face out: the control."""
import argparse, collections, json, os, random, re, sys, time
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE)); sys.path[:0] = [HERE, os.path.dirname(HERE)]
ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument('rom'); ap.add_argument('out'); ap.add_argument('step', choices=['search', 'bgb'])
ap.add_argument('--no-face', action='store_true'); a = ap.parse_args(); os.environ['GBCAM_ROM'] = os.path.abspath(a.rom); os.makedirs(a.out, exist_ok=True)
import lib; from lib import g
from link_host import new_camera
SUF = '_control' if a.no_face else ''; KF = os.path.join(a.out, 'sf2_gameface_keys%s.json' % SUF)
src = open(os.path.join(HERE, 'sf2_play.py')).read(); ns = dict(collections=collections); exec(src[src.index('def u8('):src.index('def rle(')], ns); Bot = ns['Bot']       # the bot itself, without the script around it
FACE = 'A:300 R:150 A:250 D:150 D:150 A:250 D:150 D:150 D:150 A:250 A:300 A:300 A:300 A:300 A:300 A:300 B:300 B:200 B:200'      # SHOOT, MAGIC, GAME FACE, shoot, keep, back to the main menu
ROUTE = 'A:300 D:150 A:400'
K = dict(R=g.RIGHT, L=g.LEFT, D=g.DOWN, U=g.UP, A=g.A, B=g.B)
def start_keys(route=ROUTE):
    k = [0] * 500
    for t in route.split(): b, w = t.split(':'); k += [K[b]] * 4 + [0] * int(w)
    return k
def rle(keys):
    r = []
    for k in keys:
        if r and r[-1][0] == k: r[-1][1] += 1
        else: r.append([k, 1])
    return r
def boot():
    p = os.path.join(a.out, 'camera.sav'); new_camera(a.rom, p, 3); g.set_organic(1); s = open(p, 'rb').read(); g.reset(s)
    if not a.no_face:
        for k in start_keys(FACE): g.keys(k); g.run(1)
        s = bytes(g.sram()); assert lib.cur() == (0, 1) and s[0x10D1] == 1, lib.cur(); p = os.path.join(a.out, 'face.sav'); open(p, 'wb').write(s); g.reset(s)
    return p
if a.step == 'search':
    boot(); keys = start_keys(); t0 = time.time()
    for k in keys: g.keys(k); g.run(1)
    assert lib.cur()[0] == 7 and g.peek(0xD581) == (not a.no_face), (lib.cur(), g.peek(0xD581))
    b = Bot(g, lib); snaps = []; f0 = f = len(keys); rng = random.Random(1); noise = fails = nm = 0; fights = []
    while time.time() - t0 < 1500:
        if (f - f0) % 20 == 0: snaps.append((f, g.snapshot()))
        if noise:
            if f % 6 == 0: nm = rng.choice((-1, 0, 1))
            key = {-1: g.LEFT, 0: 0, 1: g.RIGHT}[nm]; b.observe(); noise -= 1
            if all(g.peek(0xD827 + i) >= 0xFC for i in range(3)) and rng.random() < 0.15: key |= g.A
        else: key = b.choose()
        w0, v = g.peek(0xD863), g.peek(0xD88F); g.keys(key); g.run(1); keys.append(key); f += 1; w1 = g.peek(0xD863)
        if g.peek(0xD88D) == 1 or lib.cur() [0] != 7 or lib.cur()[1] in (3, 4):
            fails += 1; j = min(len(snaps) - 1, 1 + fails % 7); del snaps[len(snaps) - j:]; f, sn = snaps.pop(); g.restore(sn); keys = keys[:f]; noise = rng.choice((20, 40, 60, 80)); b = Bot(g, lib); fights = [x for x in fights if x[0] < f]; continue
        if w1 != w0 and w1 in (9, 10): fights.append((f, w1, v)); print(f, 'boss', v, 'fight' if w1 == 9 else 'destroyed', flush=True)
        if w1 == 10 and v == 2: break
    n = f
    for _ in range(120): keys.append(0); g.keys(0); g.run(1)
    json.dump(dict(face_session='' if a.no_face else FACE, route=ROUTE, first_bot_frame=f0, frames=len(keys), rollbacks=fails, events=[dict(frame=x, wave_state=w, boss_variant=v) for x, w, v in fights], keys=rle(keys)), open(KF, 'w')); print('done', n, 'roll-backs', fails, '%.0f s' % (time.time() - t0))
else:
    import bgb_run, shutil
    J = json.load(open(KF)); keys = [k for k, n in J['keys'] for _ in range(n)]; sav = boot(); B = {g.RIGHT: 16, g.LEFT: 32, g.UP: 64, g.DOWN: 128, g.A: 1, g.B: 2, g.SELECT: 4, g.START: 8}
    dem = bytearray(1); cut = {}; fight = [e['frame'] for e in J['events'] if e['wave_state'] == 9 and e['boss_variant'] == 2][-1]
    for i, k in enumerate(keys):
        v = g.L.gb_vblanks(); g.keys(k); g.run(1); dem += bytes([sum(x for m, x in B.items() if k & m)]) * (g.L.gb_vblanks() - v)
        if i == fight + 220: cut['fight'] = len(dem)
    os.environ['BGB_WP'] = ','.join(['D88F//w/VARIANT %pc% %a%', '07:693A//x/THIRD_BOSS_TEST variant %(d88f)% gameface %(d581)%', '07:6767//x/BOSS_DESTROYED variant %(d88f)% gameface %(d581)%', 'D88D//w/SHIP %a%', 'D863//w/WAVE %a%', 'D581//w/GAMEFACE %pc% %a%'])
    res = {}
    for name, d in (('fight', dem[:cut['fight']]), ('end', dem)):
        r = bgb_run.run(a.rom, sav, os.path.join(a.out, 'bgb_' + name + SUF), [], demo=bytes(d), timeout=1500); w = r['st']['WRAM']; L = [l.strip() for l in open(os.path.join(bgb_run.BGB, 'debugmsg.txt'), errors='replace')]
        res[name] = dict(end='%02X:%02X' % (r['mode'], r['state']), wave_state=w[0x1863], boss_variant=w[0x188F], score=w[0x1868:0x186C][::-1].hex(), gameface=w[0x1581], third_boss_test=[l for l in L if l.startswith('THIRD')][:2], destroyed=[l for l in L if l.startswith('BOSS')])
    res['core_end'] = dict(end='%02X:%02X' % lib.cur(), wave_state=g.peek(0xD863), boss_variant=g.peek(0xD88F), score=bytes(g.peek(0xD86B - i) for i in range(4)).hex(), gameface=g.peek(0xD581))
    json.dump(res, open(os.path.join(a.out, 'sf2_gameface_bgb%s.json' % SUF), 'w'), indent=1); print(json.dumps(res, indent=1))
