#!/usr/bin/env python3
"""The photo exchange of the three retail ROMs run in two instances of the link core (ROADMAP item 14, 2026-11-29; docs §14).

  tools/core_link_retail.py TAG ROM SAVEDIR [--out roms/<folder>/trace/cov_<tag>_link.npz] [--report roms/<folder>/trace/link_core_<tag>.csv]
  TAG = jp | us | gold;  SAVEDIR = the synthetic saves of tools/make_synthetic_seed_saves.py

Why: the link runs of docs §14 / §15.1 (in the Japanese merge cov_jp_runs.npz) were made by a host script that was not kept, and the
international and Gold ROMs had none in the core (only BGB witnesses). This is a kept one, for the three ROMs alike: the host of
tools/kitty_core_link.py (two copies of coverage/src/gbcov8.c, run in turn 16 cycles at a time, transfers joined on the same cycle;
the core's sensor model is on, at the default light), with the key paths of tools/jp/bgb_link.py: from power-on (403 frames), B,
Select, Up, A, Down, A = the link screen (mode $0E); on it Left = send, Right = receive, A = the hello (the unit that presses A first
is the initiator, docs §14.1). Saves (synthetic stand-ins, coverage/save_conditions.md): CE10238211 (a full album, 30 photos: the
album-full bit of the info byte), CE10785322 (20+ photos), CE10063189 (no photo).
Scenarios (each from power-on, both units):
  send            the initiator (CE10785322) sends: Left, A, A = photo 0, A = confirm; the responder (CE10063189) waits
  receive         the initiator (CE10063189) receives: Right, A, browses the responder's album (CE10785322), A = a photo; the
                  responder confirms with A
  receive_B_confirm   as receive, the responder refuses with B in the confirmation dialog ($EF in the SYNC exchange: back to browsing)
  receive_B_browse    as receive, the initiator presses B while browsing ($EF as command: both units back to the main menu)
  send_to_full    the initiator sends to a full album (CE10238211, 30 photos)
  cable_pulled    as send, the cable is taken out once the data transfer has started (no byte from then on)
  no_partner      the initiator presses A with nobody at the other end (every byte reads $FF: re-armed as responder, docs §14.2)
  receive_scroll  (2026-12-05) as receive, from a full album (CE10238211, 30 photos): the receiver presses Right 30 times, page after
                  page to the last one (positions 30-31 blank), then A on a photo; the responder confirms with A
  receive_cable_pulled  (2026-12-05) as receive, the cable taken out during the first thumbnail page (the 180-frame deadline runs out)
  send_male_to_female, receive_male_from_female  (2026-12-05) as send / receive, the two owners given a sex first by the game's own
                  profile editor in the core (with_sex): the receiver's counters of photos received from boys / girls
                  (Counters_IncReceivedBySender, from the giver's byte $CFFF) and the tag's F12 / F13 (02:4660, the receiver's own sex)
--sniff DIR also writes one byte log per scenario, DIR/<scenario>.csv (link_protocol/sniff_logs/, columns in link_protocol/README.md):
one row per serial byte, with the states of both units read when the clock unit starts the byte; unit A = the initiator.
Writes the coverage of all scenarios (ex / dr / rdr, organic, no poke) and a report: scenario, unit, the end mode:state, the
mode:state changes in order, bytes moved, the photo count $D561 at the end.
"""
import sys, os, csv, argparse, tempfile, subprocess, shutil, ctypes as C
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
FOLDER = dict(jp='jp_rev_a', us='us_eu', gold='gold')
ap = argparse.ArgumentParser(); ap.add_argument('tag', choices=list(FOLDER)); ap.add_argument('rom'); ap.add_argument('savedir')
ap.add_argument('--out'); ap.add_argument('--report'); ap.add_argument('--only', help='comma-separated scenario names (a test)')
ap.add_argument('--sniff', help='directory for the per-scenario byte logs'); a = ap.parse_args()
TD = os.path.join(REPO, 'roms', FOLDER[a.tag], 'trace')
OUT = a.out or os.path.join(TD, 'cov_%s_link.npz' % a.tag); REP = a.report or os.path.join(TD, 'link_core_%s.csv' % a.tag)
FRAME, SL, N = 70224, 16, 1 << 20          # 16 cycles a slice: the first thumbnail page of the receive flow arrives with 1 tick of its 180 left; with 96 the latency added to each byte makes it miss (docs §13.9)
BIT = dict(Right=1, Left=2, Up=4, Down=8, A=16, B=32, Select=64, Start=128)          # the core's key byte
TMP = tempfile.mkdtemp(prefix='retail_link_'); LIBS = []
for n in ('a', 'b'):
    p = os.path.join(TMP, 'gbcov8_%s.so' % n)
    subprocess.check_call(['cc', '-O2', '-shared', '-fPIC', '-o', p, os.path.join(REPO, 'coverage', 'src', 'gbcov8.c'), '-lm']); LIBS.append(C.CDLL(p))
for L in LIBS:
    L.gb_load_rom.argtypes = [C.c_char_p]; L.gb_reset.argtypes = [C.c_char_p, C.c_size_t]
    L.gb_set_keys.argtypes = [C.c_uint8]; L.gb_peek.argtypes = [C.c_uint16]; L.gb_peek.restype = C.c_uint8
    L.gb_run_link.argtypes = [C.c_int]; L.gb_run_link.restype = C.c_int64
    L.gb_link_out.restype = C.c_uint8; L.gb_link_cd.restype = C.c_int32; L.gb_link_sc.restype = C.c_uint8; L.gb_link_sb.restype = C.c_uint8
    L.gb_link_set_rx.argtypes = [C.c_uint8]; L.gb_link_deliver.argtypes = [C.c_uint8, C.c_int32]
    L.gb_link_enable.argtypes = [C.c_int]; L.gb_set_organic.argtypes = [C.c_int]
    for f in ('gb_cov_exec_ptr', 'gb_cov_dread_ptr', 'gb_cov_reader_ptr', 'gb_sram_ptr'): getattr(L, f).restype = C.c_void_p
    assert L.gb_load_rom(a.rom.encode()) > 0
def arr(L, f, n, t=C.c_uint8): return np.ctypeslib.as_array(C.cast(getattr(L, f)(), C.POINTER(t)), shape=(n,))
def S(n):
    if '+' in n: return GIVER[n]
    return open(os.path.join(a.savedir, n + '.sav'), 'rb').read()
def demo(seq, boot=403):
    k = [0] * boot
    for x, hold, wait in seq: k += [BIT.get(x, 0)] * hold + [0] * wait
    return k
COMMON = [('B', 12, 60), ('Select', 8, 100), ('Up', 8, 60), ('A', 8, 150), ('Down', 8, 60), ('A', 8, 200)]     # tools/jp/bgb_link.py
def taps(k, n, w): return [(k, 8, w)] * n
SEND = COMMON + [('Left', 8, 40), ('A', 8, 400), ('A', 8, 200), ('A', 8, 1500)]
RECV = COMMON + [('Right', 8, 40), ('A', 8, 600), ('A', 8, 600)]
WAIT = COMMON + [('-', 8, 600)]
RESP_A = WAIT + taps('-', 1, 900) + taps('A', 12, 120)            # the responder presses A now and then (the confirmation dialog)
RESP_B = WAIT + taps('-', 1, 900) + taps('B', 12, 120)
# (2026-12-05) a giver with a sex in its owner profile ($DA56 / SRAM $AFC5: bit 0 male, bit 1 female), set by the game's own profile
# editor (mode $08) in the core, from power-on (650 frames): title A, Start, A (the owner card), A (name), Down x 4, Right x 16, A
# (END of the name grid), Right (male) or Right x 2 (female), A, then Down, A twice more (date, blood type left unknown) and END.
# The receiver's Counters_IncReceivedBySender (JP 07:4A17) reads the giver's byte from the link buffer ($CFFF).
def _tok(k, w=0): return (k, 4, 24 + w)
PROFILE = ([_tok('A', 120), _tok('Start', 120), _tok('A', 120), _tok('A', 30)] + [_tok('Down', 10)] * 4 + [_tok('Right', 10)] * 16 +
           [_tok('A', 120)])
PROFILE_END = [_tok('Down', 20), _tok('A', 120)] + [_tok('Down', 20), _tok('Down', 20), _tok('A', 120)] * 2
def with_sex(save, sex):
    L = LIBS[0]; sv = S(save); L.gb_cov_clear(); L.gb_reset(sv, len(sv)); L.gb_set_organic(1); L.gb_link_enable(0)
    for k in demo(PROFILE + [_tok('Right', 20)] * sex + [_tok('A', 60)] + PROFILE_END, boot=650): L.gb_set_keys(k); L.gb_run_frames(1)
    sr = bytes(arr(L, 'gb_sram_ptr', 0x20000)); assert sr[0x2FC5] == sex and L.gb_peek(0xDA56) == sex, 'profile: sex not set'
    return sr
GIVER = {}
SCEN = [  # name, initiator (save, keys), responder (save, keys), free frames, cut at the initiator's mode:state
    ('send', ('CE10785322', SEND), ('CE10063189', WAIT), 2500, None),
    ('receive', ('CE10063189', RECV), ('CE10785322', RESP_A), 2500, None),
    ('receive_B_confirm', ('CE10063189', RECV + taps('A', 4, 300)), ('CE10785322', RESP_B), 2500, None),
    ('receive_B_browse', ('CE10063189', COMMON + [('Right', 8, 40), ('A', 8, 600), ('Right', 8, 200), ('B', 8, 600)]), ('CE10785322', WAIT), 2000, None),
    ('send_to_full', ('CE10785322', SEND), ('CE10238211', WAIT), 2500, None),
    ('cable_pulled', ('CE10785322', SEND), ('CE10063189', WAIT), 2500, 'data'),
    ('no_partner', ('CE10785322', SEND), None, 1500, None),
    # (2026-12-05, after the owner's capture of real Game Boys, docs §14.10) the receiver browses page after page with the D-pad
    ('receive_scroll', ('CE10063189', COMMON + [('Right', 8, 40), ('A', 8, 600)] + taps('Right', 30, 260) + [('A', 8, 600), ('A', 8, 600)]),
                       ('CE10238211', WAIT + taps('-', 1, 900) + taps('A', 40, 300)), 3000, None),
    ('receive_cable_pulled', ('CE10063189', RECV), ('CE10785322', RESP_A), 2500, 'data'),
    # (2026-12-05) both owners have a sex in their profile: the receiver counts the photo as received from a boy / a girl (its own
    # counters, from the giver's byte $CFFF) and adds the hop to the photo's tag by its own sex (F12 male / F13 female, 02:4660)
    ('send_male_to_female', ('CE10785322+male', SEND), ('CE10063189+female', WAIT), 2500, None),
    ('receive_male_from_female', ('CE10063189+male', RECV), ('CE10785322+female', RESP_A), 2500, None),
]
if a.only: SCEN = [x for x in SCEN if x[0] in a.only.split(',')]
for _n in sorted(set(x[1][0] for x in SCEN) | set(x[2][0] for x in SCEN if x[2])):
    if '+' in _n: b, sx = _n.split('+'); GIVER[_n] = with_sex(b, dict(male=1, female=2)[sx])
EX = np.zeros(N, np.uint8); DR = np.zeros(N, np.uint8); RDR = np.zeros(N, np.uint32); rows = []
for name, ini, resp, after, cut in SCEN:
    U = []
    for L, role, spec in ((LIBS[0], 'initiator', ini), (LIBS[1], 'responder', resp)):
        if spec is None: continue
        sv = S(spec[0]); L.gb_cov_clear(); L.gb_reset(sv, len(sv)); L.gb_set_organic(1); L.gb_link_enable(1)
        U.append(dict(L=L, role=role, save=spec[0], t=0, keys=demo(spec[1]), modes=[], pend=None))
    end = (max(len(u['keys']) for u in U) + after) * FRAME; moved = 0; pulled = False; log = []
    for k, u in enumerate(U): u['name'] = 'AB'[k]
    def pk(x, ad): return x['L'].gb_peek(ad)
    def phase(m):   # from the clock unit's link state: $DC44 connected, $DC51 stage (docs §14.3)
        c, st = pk(m, 0xDC44), pk(m, 0xDC51)
        if st == 0: return 'DATA' if c else 'HELLO'
        return {1: 'PRELUDE' if c else 'INFO', 2: 'COMMAND', 3: 'SYNC'}.get(st, 'STAGE%d' % st)
    def note(m, b):  # a row for the byte that unit m starts to clock (b = the byte it sends)
        A = U[0]; B_ = U[1] if len(U) == 2 else None; ix = pk(m, 0xDC4C) << 8 | pk(m, 0xDC4D); ph = phase(m)
        st = lambda x, ad: '%02X' % pk(x, ad) if x else ''
        log.append(dict(n=len(log), frame=m['t'] // FRAME, master=m['name'], master_tx='%02X' % b, master_rx='FF', phase=ph,
                        data_index=('first(not stored)' if ix == 0xFFFF else ix) if ph == 'DATA' else '',
                        A_stage=pk(A, 0xDC51), B_stage=pk(B_, 0xDC51) if B_ else '', A_cmd=st(A, 0xDC56), B_cmd_rx=st(B_, 0xDC59),
                        A_ready=st(A, 0xDC5B), B_ready=st(B_, 0xDC5B), delivered=0))
        return log[-1]
    while min(u['t'] for u in U) < end:
        i = 0 if len(U) == 1 or U[0]['t'] <= U[1]['t'] else 1; u = U[i]; p = U[1 - i] if len(U) == 2 else None; L = u['L']
        f = u['t'] // FRAME; L.gb_set_keys(u['keys'][f] if f < len(u['keys']) else 0)
        r = L.gb_run_link(SL); u['t'] += r >> 2; ev = r & 3
        m = (L.gb_peek(0xD5CE), L.gb_peek(0xD5CF))
        if not u['modes'] or u['modes'][-1][:2] != m: u['modes'].append(m + (u['t'] // FRAME,))
        if cut == 'data' and moved > 64: pulled = True
        if p is None or pulled:                              # nobody at the other end, or the cable out: a clock unit reads $FF
            if ev & 1: note(u, L.gb_link_out()); L.gb_link_set_rx(0xFF)
            continue
        PL = p['L']
        if ev & 1:                                           # u clocks a byte
            b = L.gb_link_out(); psc = PL.gb_link_sc(); row = note(u, b)
            if psc & 0x81 == 0x80: rx = PL.gb_link_sb(); L.gb_link_set_rx(rx); PL.gb_link_deliver(b, L.gb_link_cd()); moved += 1; row.update(master_rx='%02X' % rx, delivered=1)
            elif psc & 0x81 == 0x81 and PL.gb_link_cd() > 0: rx = PL.gb_link_out(); L.gb_link_set_rx(rx); PL.gb_link_set_rx(b); moved += 1; row.update(master_rx='%02X' % rx, delivered=1)
            else: L.gb_link_set_rx(0xFF); u['pend'] = b; u['prow'] = row   # nobody armed yet: $FF unless the partner arms during the transfer
        if ev & 2 and p['pend'] is not None and PL.gb_link_cd() > 0:    # u arms during p's transfer
            rx = L.gb_link_sb(); PL.gb_link_set_rx(rx); L.gb_link_deliver(p['pend'], PL.gb_link_cd()); p['pend'] = None; moved += 1; p['prow'].update(master_rx='%02X' % rx, delivered=1)
        if u['pend'] is not None and L.gb_link_cd() <= 0: u['pend'] = None
    if a.sniff:
        os.makedirs(a.sniff, exist_ok=True)
        cols = ['n', 'frame', 'master', 'master_tx', 'master_rx', 'phase', 'initiator_tx', 'responder_tx', 'data_index', 'A_stage', 'B_stage', 'A_cmd', 'B_cmd_rx', 'A_ready', 'B_ready', 'delivered']
        with open(os.path.join(a.sniff, name + '.csv'), 'w', newline='') as f:
            w = csv.DictWriter(f, cols, lineterminator='\n'); w.writeheader()
            for r in log:
                r['initiator_tx'], r['responder_tx'] = (r['master_tx'], r['master_rx']) if r['master'] == 'A' else (r['master_rx'], r['master_tx'])
                w.writerow(r)
    for u in U:
        L = u['L']; ex, dr, rd = arr(L, 'gb_cov_exec_ptr', N), arr(L, 'gb_cov_dread_ptr', N), arr(L, 'gb_cov_reader_ptr', N, C.c_uint32)
        mk = (RDR == 0) & (rd > 0); RDR[mk] = rd[mk]; EX[:] = np.where((EX == 1) | (ex == 1), 1, np.where((EX != 0) | (ex != 0), 2, 0)); DR[:] = np.maximum(DR, dr)   # ex: 1 = opcode byte (wins), 2 = operand
        seq = [x for x in u['modes'] if x[0] != 0x00]
        rows.append([name, u['role'], u['save'], '%02X:%02X' % u['modes'][-1][:2], ' '.join('%02X:%02X@%d' % x for x in seq)[:1200], moved, L.gb_peek(0xD561)])
        print('%-18s %-9s %-11s end %s  bytes %6d  photos %d  DC50 %02X DBCF %02X DC4E %02X DC4F %02X DC5B %02X' % (name, u['role'], u['save'], rows[-1][3], moved, rows[-1][6], L.gb_peek(0xDC50), L.gb_peek(0xDBCF), L.gb_peek(0xDC4E), L.gb_peek(0xDC4F), L.gb_peek(0xDC5B)), flush=True)
shutil.rmtree(TMP, ignore_errors=True)
os.makedirs(os.path.dirname(OUT), exist_ok=True); np.savez_compressed(OUT, ex=EX, dr=DR, rdr=RDR)
with open(REP, 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['scenario', 'unit', 'save', 'end', 'modes', 'bytes_moved', 'photos_D561']); w.writerows(rows)
print('core_link_retail %s: %d scenarios, executed %d bytes -> %s, %s' % (a.tag, len(SCEN), int((EX != 0).sum()), os.path.relpath(OUT, REPO), os.path.relpath(REP, REPO)))
