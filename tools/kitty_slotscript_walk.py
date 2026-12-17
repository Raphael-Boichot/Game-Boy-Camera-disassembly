#!/usr/bin/env python3
"""Hello Kitty: walk the scripts of the script slots (bank $01) and write their pointer words as hand-read records (2026-12-17).

  tools/kitty_slotscript_walk.py [ROM]            the walk; rewrites its rows of disasm/rom_operands_manual_kitty.csv
  tools/kitty_slotscript_walk.py --seeds [ROM]    first: the script positions the slots hold in the core's organic paths
                                                  (trace/slotscript_seeds_kitty.json)

Six script slots of 20 bytes at $DC67 (ScriptSlots_Add, ScriptSlots_Run; loaded into hFFDA-hFFED while they run). A slot record is
4 bytes {script, per-frame callback} (ScriptSlots_Add copies them to +2 / +4). A script is a list of words run by ScriptSlots_Run with
bank $01 mapped: bit 7 clear, a command (bank $00 or $01) called with its arguments after it (carry set: the next word in the same
frame); bit 7 set, a wait of that many frames, then the address of a map that ScriptSlots_Tick copies with Map_CopyRect from the bank
held in hFFE8 (the command ScriptCmd_SetE8), to the VRAM address hFFE3 / hFFE4 | hFFE5, size hFFE1 / hFFE2. The walk starts from the
records handed to ScriptSlots_Add (`ld de, X` in the code, the table Mode03_State0E_Tbl74EE, the records of ObjCmd_StartSlotScript
already in the manual table), from the scripts handed to ScriptSlot_StartScript, and from the seeds; each command's argument count
comes from the table below or from its code (the reader of tools/kitty_objscript_walk.py). Every word that holds an address (a
command, a jump target, a callback, a map in the bank of the last SetE8) becomes a row with bank_site `record`: `dw Label` in the
source, so that bank $01 can move (README, L5).
"""
import collections, csv, glob, json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
args_ = [x for x in sys.argv[1:] if not x.startswith('--')]
if '--one' in sys.argv: args_ = sys.argv[sys.argv.index('--one') + 2:]
ROM = args_[0] if args_ else '/root/work/roms/pocketcamera_kitty.gb'
SEEDS = os.path.join(KD, 'trace', 'slotscript_seeds_kitty.json')
SLOTS, SLOTSZ = 0xDC67, 0x14

if '--seeds' in sys.argv:
    if '--one' in sys.argv:                           # one path in its own process (the core keeps state between ROMs)
        sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
        path = sys.argv[sys.argv.index('--one') + 1]
        BIT = dict(A=1, B=2, Select=4, Start=8, Right=0x10, Left=0x20, Up=0x40, Down=0x80)
        def cm(b): return ((b << 4) | (b >> 4)) & 0xFF
        def tap(k):
            if k == '-': return [0] * 98
            ks, n = (k.split('*') + [None])[:2]; b = cm(sum(BIT[x] for x in ks.split('+')))
            return [b] * int(n) if n else [b] * 8 + [0] * 90
        G.load_rom(ROM); G.reset(bytes(0x20000)); G.run(600); base = bytearray(bytes(G.sram()))
        KITTS = bytes(base[:0x100A]) + b'\x99\x99\x99' + bytes(base[0x100D:])
        r = next(r for r in csv.DictReader(open(os.path.join(KD, 'trace', 'paths_kitty.csv'))) if r['path'] == path)
        seq = [None] * 700 + ([x for t in 'A A A B'.split() for x in tap(t)] if r['keys'].startswith('photo:') else [])
        seq += [x for t in r['keys'].split(':', 1)[-1].split() for x in tap(t)] + [0] * 120
        G.load_rom(ROM); G.reset(KITTS); W = G.wram(); out = set()
        for k in seq:
            if k is not None: G.keys(k)
            G.run(1)
            for i in range(6):
                s = bytes(W[SLOTS - 0xC000 + SLOTSZ * i: SLOTS - 0xC000 + SLOTSZ * (i + 1)])
                if s[1] == 0x80 or not (s[0] | s[1]): continue
                out.add(('scr', s[2] | s[3] << 8)); out.add(('cb', s[4] | s[5] << 8))
        print(json.dumps(sorted(out)))
        sys.exit(0)
    import subprocess
    got = set()
    for r in csv.DictReader(open(os.path.join(KD, 'trace', 'paths_kitty.csv'))):
        if r['kind'] != 'organic': continue
        try: o = subprocess.run([sys.executable, os.path.abspath(__file__), '--seeds', '--one', r['path'], ROM], capture_output=True, text=True, check=True)
        except subprocess.CalledProcessError: continue    # a path with a token that is not a key
        got.update(tuple(x) for x in json.loads(o.stdout))
    json.dump({'scr': sorted(v for k, v in got if k == 'scr'), 'cb': sorted(v for k, v in got if k == 'cb')}, open(SEEDS, 'w'), indent=0)
    print('seeds', len(got)); sys.exit(0)

R = open(ROM, 'rb').read()
S = {}
for l in open(os.path.join(KD, 'pocketcamera_kitty.sym')):
    m = re.match(r'([0-9a-f]{2}):([0-9a-f]{4}) (\w+)$', l)
    if m: S[(int(m.group(1), 16), int(m.group(2), 16))] = m.group(3)
def off(b, a): return b * 0x4000 + a - 0x4000 if a >= 0x4000 else a
def w(a, b=1): o = off(b, a); return R[o] | R[o + 1] << 8
def is1(v): return 0x4000 <= v < 0x8000

# argument counts read from a command's code (as tools/kitty_objscript_walk.py)
OPL = [1] * 256
for o in (0x01, 0x11, 0x21, 0x31, 0x08, 0xC2, 0xC3, 0xC4, 0xCA, 0xCC, 0xCD, 0xD2, 0xD4, 0xDA, 0xDC, 0xEA, 0xFA): OPL[o] = 3
for o in (0x06, 0x0E, 0x16, 0x1E, 0x26, 0x2E, 0x36, 0x3E, 0x18, 0x20, 0x28, 0x30, 0x38, 0xC6, 0xCE, 0xD6, 0xDE, 0xE6, 0xEE, 0xF6, 0xFE, 0xE0, 0xF0, 0xE8, 0xF8, 0xCB, 0x10): OPL[o] = 2
def nargs(o, limit=60):
    n = 0; i = 0
    while i < limit:
        c = R[o + i]
        if c in (0xE5, 0xC9): return n, True
        if c in (0x2A, 0x23): n += 1
        elif c in (0x3A, 0x2B): n -= 1
        elif c in (0x21, 0xE1, 0xE9, 0x18, 0x20, 0x28, 0x30, 0x38, 0xC2, 0xC3, 0xCA, 0xD2, 0xDA, 0xC0, 0xC8, 0xD0, 0xD8, 0xCD, 0x09, 0x19, 0x29, 0x39, 0xF9): return n, False
        i += OPL[c]
    return n, False

# the commands of ScriptSlots_Run read by hand (2026-12-17): name -> (arguments, kind); c continue, j jump, x end, e SetE8, b JumpByByte
CMD = {0x58F7: ('Jump', 2, 'j'), 0x5901: ('Loop', 2, 'l'), 0x58DC: ('End', 0, 'x'), 0x58E3: ('Hold', 0, 'x'), 0x58E9: ('Wait', 2, 'c'),
       0x5957: ('JumpByByte', 2, 'b'), 0x58B2: ('Sound', 2, 'c'), 0x58EF: ('SetCallback', 2, 'k'), 0x5802: ('SetD8E0FF', 0, 'c'),
       0x5809: ('AddE3', 2, 'c'), 0x590C: ('SetE8', 1, 'e'), 0x5911: ('SetE3', 2, 'c'), 0x5919: ('SetE5', 1, 'c'), 0x591E: ('SetE1', 2, 'c'),
       0x5926: ('SetEA', 1, 'c'), 0x592B: ('SetEB', 1, 'c'), 0x5930: ('SetEC', 1, 'c'), 0x5935: ('SetED', 1, 'c'), 0x593A: ('AddEC', 1, 'c'),
       0x5942: ('AddE3_B', 2, 'c'),
       # the record book's counters: a loop count from the digit, or a jump to the 2-byte target when the digit is 0
       0x5691: ('RecordBook_CountHundreds', 2, 'l'), 0x56B1: ('RecordBook_CountTens', 2, 'l'), 0x56BD: ('RecordBook_CountUnits', 2, 'l')}

# entries: records and scripts named by the code
entries = []
for f in sorted(glob.glob(os.path.join(KD, 'src', 'bank_0*.asm'))):
    bank = int(f[-7:-4], 16); ins = []
    for l in open(f, encoding='utf-8').read().split('\n'):
        m = re.search(r';\s*\$([0-9A-F]{4})\s*$', l)
        if l.startswith(' ') and m and not l.strip().startswith(';'): ins.append((int(m.group(1), 16), l.split(';')[0].strip()))
    for k, (pc, t) in enumerate(ins):
        if not t.startswith('ld de, '): continue
        for pc2, t2 in ins[k + 1:k + 5]:
            if re.match(r'ld hl, ScriptSlots_Add\b', t2): entries.append(('rec', w(pc + 1, bank), 'code %02X:%04X' % (bank, pc))); break
            if re.match(r'(jp|call) ScriptSlot_StartScript\b', t2): entries.append(('scr', w(pc + 1, bank), 'code %02X:%04X' % (bank, pc))); break
            if re.match(r'(ld de|call |jp |ret)', t2): break
for j in range(4): entries.append(('rec', w(0x74EE + 2 * j, 5), 'Mode03_State0E_Tbl74EE'))
for r in csv.DictReader(open(os.path.join(KD, 'disasm', 'rom_operands_manual_kitty.csv'), encoding='utf-8')):
    if r['bank'] == '01' and r['bank_site'] == 'record' and r['site'].startswith('02:'): entries.append(('rec', int(r['value'][1:], 16), 'ObjCmd_StartSlotScript ' + r['site']))
if os.path.exists(SEEDS):
    sd = json.load(open(SEEDS))
    entries += [('scr', v, 'run') for v in sd['scr']] + [('cb', v, 'run') for v in sd['cb']]

words = {}       # bank-1 address of a word -> (target bank, why)
seen = set(); stopped = []; unknown = set(); todo = collections.deque((k, v, 0) for k, v, _ in entries)
def put(a, v, b, why):
    if v < 0x4000: b = 0
    elif not b: return
    words[a] = (b, why)
while todo:
    kind, a, e8 = todo.popleft()
    if kind == 'cb' or not is1(a): continue
    if kind == 'rec':
        if ('r', a) in seen: continue
        seen.add(('r', a)); s, cb = w(a), w(a + 2)
        put(a, s, 1, 'the script of a slot record'); put(a + 2, cb, 1, 'the per-frame callback of a slot record')
        todo.append(('scr', s, 0)); continue
    if (a, e8) in seen: continue
    seen.add((a, e8)); n = 0
    while n < 300 and is1(a):
        n += 1; x = w(a)
        if x & 0x8000:
            m = w(a + 2)
            if is1(m) and e8 >= 2: put(a + 2, m, e8, 'a map copied by ScriptSlots_Tick from the bank of the last SetE8 ($%02X)' % e8)
            a += 4; continue
        b_ = 1 if x >= 0x4000 else 0
        if (b_, x) not in S and not any(lo <= x < lo + 0x40 for lo in (0x58E3, 0x58EF, 0x5926)):
            stopped.append(a); break                        # not a routine: the decode is off; stop
        put(a, x, 1, 'a script command')
        c = CMD.get(x)
        if c is None:
            na, ok = nargs(off(b_, x))
            if not ok: unknown.add(x); break
            a += 2 + na; continue
        nm, p, k = c
        if k in 'jl': t = w(a + 2); put(a + 2, t, 1, 'the target of ' + ('ScriptCmd_' + nm if nm in ('Jump', 'Loop') else nm)); todo.append(('scr', t, e8))
        if k == 'k': put(a + 2, w(a + 2), 1, 'the per-frame callback set by the script')
        if k == 'e': e8 = R[off(1, a + 2)]
        if k == 'b':
            j = 0
            while j < 16:
                t = w(a + 4 + 2 * j)
                if not is1(t) or abs(t - a) > 0x400: break
                put(a + 4 + 2 * j, t, 1, 'an entry of the table of ScriptCmd_JumpByByte'); todo.append(('scr', t, e8)); j += 1
            break
        a += 2 + p
        if k in 'jx': break
print('entries', len(entries), 'words', len(words), 'stopped', len(stopped), ['%04X' % s for s in stopped[:12]], 'unknown commands', sorted('%04X' % u for u in unknown))

p = os.path.join(KD, 'disasm', 'rom_operands_manual_kitty.csv')
L = [l for l in open(p, encoding='utf-8').read().split('\n') if 'the slot-script walk' not in l]
open(p, 'w', encoding='utf-8').write('\n'.join(L))
existing = {r['site'] for r in csv.DictReader(open(p, encoding='utf-8'))}
rows = [['01:%04X' % a, '$%04X' % w(a), '%02X' % b, 'record', '', "C (decoded 2026-12-17, the slot-script walk from ScriptSlots_Add / ScriptSlot_StartScript): %s; written as a label so that the bank can move" % why]
        for a, (b, why) in sorted(words.items()) if '01:%04X' % a not in existing]
with open(p, 'a', encoding='utf-8', newline='') as f: csv.writer(f, lineterminator='\n').writerows(rows)
print('added', len(rows))
