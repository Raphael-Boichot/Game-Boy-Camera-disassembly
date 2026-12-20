#!/usr/bin/env python3
"""When does the prototype DEBAGAME run its black-level search? (docs §18.14, §19.9; BGB, owner's request 2026-12-20)

  tools/proto_bgb_offset_search.py PROTO_BGB.gb [SCENARIO ...]

BGB runs from 128 KiB of 0x00 with logging watchpoints: executions of PARA_SET (00:0F0A, with GAME_SEQ 0xC0A0), of the search
Sensor_FillDitherFlat (00:3732), OFFSET_DOWN (00:37D8) and CHECK_BLACK (00:37B8), every write of sensor register 0 (0xA005, value
and site) and of GAME_SEQ. Scenarios: the menu only (control), MOVIE TEST, then Select, Start, Right / Up held, B back to the menu
and MOVIE TEST again. Prints per scenario the hit counts, the GAME_SEQ writes and the sequence of register-0 values.
BGB_DIR = the BGB folder (default /home/claude/bgbx)."""
import sys, os, collections
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'jp'))
os.environ.setdefault('BGB_DIR', '/home/claude/bgbx'); os.environ.setdefault('WINEDEBUG', '-all')
WP = ','.join(['00:0F0A//x/PARASET %(c0a0)%', '00:3732//x/SEARCH %(c0a0)%', '00:37D8//x/ODOWN', '00:37B8//x/CHKBLK',
               'A005//w/R0 %a% %pc%', 'C0A0//w/SEQ %a% %pc%'])
os.environ['BGB_WP'] = WP
import bgb_run as B
import tempfile
rom = sys.argv[1]; W = tempfile.mkdtemp(prefix='proto_search_'); blank = os.path.join(W, 'blank.sav'); open(blank, 'wb').write(bytes(0x20000))
T = [('A', 4, 90)]
def menu(i): return T + [('Down', 4, 20)] * i + [('A', 4, 120)]
SC = {'title_menu': T + [('Down', 4, 20)] * 3,
      'movie': menu(3),
      'movie_select': menu(3) + [('Select', 4, 120)],
      'movie_start': menu(3) + [('Start', 4, 120)], 'movie_lr': menu(3) + [('Right', 60, 120), ('Up', 60, 120)],
      'movie_back_again': menu(3) + [('B', 240, 120), ('A', 4, 120)]}
for name in sys.argv[2:] or SC:
    r = B.run(rom, blank, os.path.join(W, name), SC[name], free=200)
    d = open(os.path.join(os.environ['BGB_DIR'], 'debugmsg.txt'), encoding='latin-1').read().split('\n') if os.path.exists(os.path.join(os.environ['BGB_DIR'], 'debugmsg.txt')) else []
    c = collections.Counter(l.strip() for l in d if l.strip())
    seqs = [l.strip() for l in d if l.startswith('SEQ')]
    r0 = [l.strip() for l in d if l.startswith('R0')]
    print('==', name, 'end GAME_SEQ', hex(r['st']['WRAM'][0xA0]) if 'WRAM' in r['st'] else None)
    print('  ', {k: v for k, v in c.items() if not k.startswith(('R0', 'SEQ'))})
    print('   SEQ writes:', seqs[:20]); print('   R0 writes:', len(r0), ' '.join(x.split()[1] for x in r0))
