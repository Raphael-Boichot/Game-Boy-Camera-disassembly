#!/usr/bin/env python3
"""Hello Kitty ROM: the 15 puzzle's time bar and its prize, measured in the core (2026-12-15).

  tools/kitty_puzzle_timer.py ROM [--out roms/hello_kitty/trace/puzzle_timer_kitty.csv]

The puzzle's prize is 20 Kitts plus 5 for each unit left in $D97C (`Mode0F_State0F`, 07:5E1D). The counter is set to $10 when the
puzzle opens (`Mode0F_State00`) and lowered by the script of bank 1 at $5117-$5224 (`Script_01_510A`): per unit, `ScriptCmd_SetLoop`
15, a wait of 60 frames that draws the next window of the 16-tile bar `Map_01_50B8`, `ScriptCmd_Loop`, then `Script_SetD97C` with
the next value. This script checks it: from the save of tools/kitty_puzzle.py (formatted by the core, Kitts set to 1000: bytes $00 $10 $00, low byte first), the
first drawing is dealt; then (1) with no key the counter is read every frame until it reaches 0 (the frame of each change), and
(2) from the same dealt board, after an idle wait of 0 to 270 seconds, the board is solved (tools/puzzle15.py) and the host's
screens are passed with A: the Kitts of the save after paying 25 and after the prize are written.
"""
import sys, os, csv, argparse
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(REPO, 'coverage', 'src'))
import puzzle15, gbcov as G
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('--out', default=os.path.join(KD, 'trace', 'puzzle_timer_kitty.csv'))
a = ap.parse_args()
BIT = dict(A=1, B=2, Select=4, Start=8, Right=0x10, Left=0x20, Up=0x40, Down=0x80)
def cm(b): return ((b << 4) | (b >> 4)) & 0xFF
def st(): return '%02X:%02X' % (G.peek(0xFF8D), G.peek(0xFF8E))
def press(k, wait=150): G.keys(cm(BIT[k])); G.run(8); G.keys(0); G.run(wait)
def kitts():                                         # the save's Kitt counter, SRAM $100A-$100C, BCD, low byte first
    s = bytes(G.sram())[0x100A:0x100D]; return int(''.join('%02X' % x for x in reversed(s)))
def board(): return [G.peek(0xD960 + j) for j in range(16)]

G.load_rom(a.rom); G.reset(bytes(0x20000)); G.run(600); base = bytearray(bytes(G.sram()))
G.reset(bytes(base[:0x100A]) + b'\x00\x10\x00' + bytes(base[0x100D:])); G.run(700)
press('A')                                           # title -> main menu
if st().startswith('01'): press('Up'); press('A')    # -> Play menu
for _ in range(4):
    if G.peek(0xD8F4) == 1: break
    press('Down')
press('A')
for _ in range(14):
    if st().startswith('0F'): break
    press('A')
for _ in range(300):                                 # the deal, as tools/kitty_puzzle.py
    if st() in ('0F:0A', '0F:0B', '0F:0C'): break
    G.run(10)
last, still = None, 0
for _ in range(300):
    G.run(10); bd = board(); still = still + 1 if bd == last else 0; last = bd
    if still >= 6 and bd != list(range(16)) and st() == '0F:0A': break
dealt = G.snapshot(); paid = kitts()
rows = [['run', 'frame_after_deal', 'D97C', 'kitts_after_paying', 'kitts_after_prize', 'prize', 'screen']]
# (1) the counter with no key
G.restore(dealt); prev = G.peek(0xD97C); rows.append(['idle', 0, prev, paid, '', '', st()])
for f in range(1, 16 * 900 + 600):
    G.run(1); v = G.peek(0xD97C)
    if v != prev: rows.append(['idle', f, v, '', '', '', st()]); prev = v
    if v == 0 and f > 16 * 900: break
# (2) solved after a wait
for w in (0, 840, 900, 1800, 7200, 13500, 14460, 16200):
    G.restore(dealt); G.run(w); v = G.peek(0xD97C)
    for k in puzzle15.keys(board()): press(k, 40)
    ok = board() == list(range(16)); v2 = G.peek(0xD97C)
    for i in range(120):
        G.run(30)
        if st().startswith('04'): break
        if i % 8 == 7: press('A', 30)
    after = kitts()
    rows.append(['solved_after_%d' % w, w, '%d at the wait, %d when solved' % (v, v2), paid, after, after - paid if ok else 'not solved', st()])
    print(*rows[-1], flush=True)
with open(a.out, 'w', newline='') as f: csv.writer(f, lineterminator='\n').writerows(rows)
print('wrote', a.out)
