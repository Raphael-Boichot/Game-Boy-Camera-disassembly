#!/usr/bin/env python3
"""The 308 s capture of two real cameras (link_protocol/real_datalogs/, docs §14.10) played again in two linked copies of the core, exchange by exchange.

  tools/jp/link_capture_replay.py JP.gb [--out link_protocol/real_datalogs/capture_replay.csv] [--work DIR] [--demos]

Both units start from a new camera with three photos (made here in the core, no real save) and no owner sex, as the two cameras of the capture: their
owner byte is 0 on the wire. The players' choices are the ones the capture shows: who presses A first, send or receive, the photo number, the refusals.
A host presses the keys when each unit reaches the state that waits for them. For every request the row gives, for the capture and for the core: the info
bytes, the command, the answer, the sender's owner byte $CFFF, and the travel counters F12-F14 of the photo after it was stored. The transfer counters
of each unit ($DA9A-$DA9B, $DA9C-$DA9D, $DA9E, $DA9F) are the core's: they never travel on the cable.
The receiver writes the travel counters into its link buffer, and that buffer is what it sends back in its next exchange: so the real cameras show there
what they stored (F14 one higher at each hop).
--demos writes the keys of each unit, one byte a frame, and --exchange plays one exchange alone: both for tools/jp/link_capture_replay_bgb.py.
"""
import argparse, csv, ctypes as C, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE)); sys.path.insert(0, HERE); sys.path.insert(0, os.path.dirname(HERE))
ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument('rom')
ap.add_argument('--out', default=os.path.join(REPO, 'link_protocol', 'real_datalogs', 'capture_replay.csv')); ap.add_argument('--work', default=''); ap.add_argument('--demos', action='store_true'); ap.add_argument('--slack', type=int, default=0, help='idle frames added before every key, for BGB'); ap.add_argument('--exchange', type=int, default=0, help='only this exchange, from power-on and the saves xNN_P.sav / xNN_Q.sav that a full run left in --work')
a = ap.parse_args()
from link_host import Pair, KEY, new_camera
os.environ['GBCAM_ROM'] = os.path.abspath(a.rom); W = a.work or tempfile.mkdtemp(prefix='linkcap_'); os.makedirs(W, exist_ok=True)
REAL = os.path.join(REPO, 'link_protocol', 'real_datalogs')
# (leader, receive?, [(photo, given?)...]) in the order of the capture
PLAN = [('P', 0, [(1, 1)]), ('P', 0, [(0, 1)]), ('P', 0, [(0, 1)])] + [('Q', 0, [(0, 1)])] * 6 + [('Q', 1, [(2, 1)]), ('Q', 1, [(4, 0), (3, 0), (3, 1)]), ('Q', 1, [(0, 1)])] \
     + [('P', 0, [(1, 1)]), ('P', 0, [(1, 1)]), ('Q', 1, [(0, 1)])]

def capture():
    """-> one dict a request of the capture: leader, info bytes, command, answer, owner byte, the tag the giver sent, the buffer the taker sent back"""
    B = {}
    for r in csv.DictReader(open(os.path.join(REAL, 'picture_exchange_bytes.csv'))): B.setdefault(int(r['burst']), []).append((int(r['sout'], 16), int(r['sin'], 16)))
    out = []; info = None
    for r in csv.DictReader(open(os.path.join(REAL, 'picture_exchange_bursts.csv'))):
        l = B[int(r['burst'])]
        if r['kind'] == 'hello + info': info = l[1]
        if r['kind'] != 'request': continue
        cmd = l[1]; lead = 'P' if cmd[0] else 'Q'; c = cmd[0] or cmd[1]
        if c & 0x80: continue                                              # a page of thumbnails
        given = 'refused' not in r['detail']; d = l[-4096:] if given else None
        giver = (0 if lead == 'P' else 1) if not info[0 if lead == 'P' else 1] & 0x80 else (1 if lead == 'P' else 0)
        out.append(dict(t=r['t_s'], leader=lead, info=info, command=c, given=given, giver='PQ'[giver], owner=d[0xFFF][giver] if given else None,
                        sent=bytes(x[giver] for x in d) if given else b'', back=bytes(x[1 - giver] for x in d) if given else b''))
    return out

class Unit:
    """one side of the pair: its keys, one byte a frame, and its memory"""
    def __init__(s, name, i, pair): s.name = name; s.i = i; s.pair = pair; s.plan = []; s.keys = []
    def r(s, ad, n=1): return s.pair.peek(s.i, ad, n)
    def st(s): return tuple(s.r(0xD5CE, 2))
    def tap(s, k, hold=6, wait=40): s.plan += [KEY[k]] * hold + [0] * wait
    def key(s): k = s.plan.pop(0) if s.plan else 0; s.last = k; return k

def main():
    pre = 'x%02d_' % a.exchange if a.exchange else ''
    if not a.exchange:
        for n, w in (('P', 200), ('Q', 233)): new_camera(a.rom, os.path.join(W, n + '.sav'), 3, w)
    S = [open(os.path.join(W, pre + n + '.sav'), 'rb').read() for n in 'PQ']; pair = Pair(a.rom, S[0], a.rom, S[1], os.path.join(W, pre + 'so')); P, Q = Unit('P', 0, pair), Unit('Q', 1, pair); U = (P, Q); wire = pair.wire
    for L in pair.L: L.gb_vblanks.restype = C.c_uint32
    def frame():
        v = [L.gb_vblanks() for L in pair.L]; pair.frame(P.key(), Q.key())
        for u in U: u.keys += [u.last] * (pair.L[u.i].gb_vblanks() - v[u.i])          # BGB's demo player takes one byte a V-Blank (bgb_run.py)
    def until(cond, what, lim=3000):
        for _ in range(lim):
            if cond(): return
            frame()
        raise SystemExit('time-out: %s; P %02X:%02X Q %02X:%02X' % ((what,) + P.st() + Q.st()))
    def settle(u, s, n=40):
        """the unit is in mode $0E state s (a set), for n frames, with no key left to press"""
        until(lambda: u.st()[0] == 0x0E and u.st()[1] in s and not u.plan, '%s in %s' % (u.name, s))
        for _ in range(n + a.slack): frame()
    for _ in range(403): frame()
    for u in U:
        for k, h, w in [('B', 12, 60), ('Select', 8, 100), ('Up', 8, 60), ('A', 8, 150), ('Down', 8, 60), ('A', 8, 200)]: u.tap(k, h, w)
    cap = capture(); rows = []; ci = 0; dif = 0
    def cnt(u): return u.r(0xDA9A, 6).hex()
    for n, (lead, rx, req) in enumerate(PLAN, 1):
        if a.exchange and n != a.exchange: ci += len(req); continue
        A, B = (P, Q) if lead == 'P' else (Q, P); taker, giver = (A, B) if rx else (B, A)
        settle(A, {1}); settle(B, {1}); w0 = len(wire)
        if not a.exchange:
            for u in U: open(os.path.join(W, 'x%02d_%s.sav' % (n, u.name)), 'wb').write(pair.sram(u.i))
        before = (cnt(P), cnt(Q)); A.tap('Right' if rx else 'Left'); A.tap('A'); settle(A, {3}, 60)
        info = wire[w0 + 1][1:]
        for photo, ok in req:
            settle(A, {3}, 260 if rx else 20)                                 # a receiver first gets the page of thumbnails
            for _ in range(12):                                              # the cursor, one move at a time through the game's own neighbour table
                k = move(A.r(0xD5D8)[0] & 63, photo)
                if k is None: break
                A.tap(k, 6, 30); settle(A, {3}, 20)
            w1 = len(wire); A.tap('A', 6, 60)
            if not rx: settle(A, {5}, 40); A.tap('A', 6, 60)
            else: settle(B, {14}, 60); B.tap('A' if ok else 'B', 6, 60)
            until(lambda: wire_has(wire, w1), 'command'); c = wire[w1 + 1]; cb = c[1] or c[2]; owner = ''
            if ok:
                until(lambda: P.st()[1] in (9, 17, 0, 1) and Q.st()[1] in (9, 17, 0, 1) and len(wire) - w1 > 4096, 'the transfer', 4000)
                for _ in range(150): frame()
                stored = taker.r(0xCF12, 3).hex(); owner = '%02x' % taker.r(0xCFFF)[0]
            else:
                settle(A, {3}, 60); stored = ''
            real = cap[ci]; ci += 1; back = ''
            if ok:                                                           # the taker's buffer in the next transfer in which it sends one of its own bytes back as a taker, or this photo when it gives it again
                key = real['sent'][0xF34:0xF36]
                for z in cap[ci:]:
                    if not z['given']: continue
                    x = z['sent'] if z['giver'] != real['giver'] else z['back']
                    if x[0xF34:0xF36] == key and x[0xF00:0xF5C][0x55:0x5A] == b'Magic': back = x[0xF12:0xF15].hex(); break
            answer = 'given' if ok else 'refused'; ra = 'given' if real['given'] else 'refused'; rinfo = '%02x %02x' % real['info']; cinfo = '%02x %02x' % tuple(info)
            sent14 = real['sent'][0xF12:0xF15].hex() if ok else ''
            same = (rinfo, real['command'], ra, real['leader'], '%02x' % real['owner'] if ok else '') == (cinfo, cb, answer, lead, owner) and (not ok or not back or back == stored); dif += not same
            rows.append([n, real['t'], lead, 'receive' if rx else 'send', rinfo, cinfo, '%02x' % real['command'], '%02x' % cb, ra, answer, '%02x' % real['owner'] if ok else '', owner, sent14, back, stored,
                         before[0], cnt(P), before[1], cnt(Q), 'yes' if same else 'NO']); print(*rows[-1], flush=True); before = (cnt(P), cnt(Q))
        for u in U: u.tap('A', 6, 60)                                        # leaves the result screen
    H = 'exchange,capture_s,leader,leader_choice,real_info_P_Q,core_info_P_Q,real_command,core_command,real_answer,core_answer,real_owner_byte,core_owner_byte,real_F12_F14_sent,real_F12_F14_stored,core_F12_F14_stored,core_P_DA9A_DA9F_before,core_P_after,core_Q_before,core_Q_after,same'.split(',')
    with open(a.out, 'w', newline='') as f: w = csv.writer(f, lineterminator='\n'); w.writerow(H); w.writerows(rows)
    if a.demos:
        for _ in range(300): frame()
        for u in U: open(os.path.join(W, pre + u.name + '.keys'), 'wb').write(bytes([0] + u.keys))
    print('link_capture_replay: %d requests, %d transfers, %d different; %d frames -> %s' % (len(rows), sum(r[9] == 'given' for r in rows), dif, len(P.keys), a.out))
def wire_has(w, i): return len(w) > i + 1
def move(cur, goal):
    """the first key of the shortest way between two photos of a page (LinkPick_Navigate_Tbl4E5D, 07:4E5D: left, right, up, down); None: there"""
    t = open(a.rom, 'rb').read()[0x1CE5D:]; seen = {cur: None}; todo = [cur]
    while todo:
        c = todo.pop(0)
        if c == goal: return seen[c]
        for k, n in zip(('Left', 'Right', 'Up', 'Down'), t[4 * c:4 * c + 4]):
            if n < 8 and n not in seen: seen[n] = seen[c] or k; todo.append(n)
if __name__ == '__main__': main()
