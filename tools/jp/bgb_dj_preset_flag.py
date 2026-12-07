#!/usr/bin/env python3
"""D.J.: does loading a preset tune change `wSavedTunePresent` ($D9D2)? (ROADMAP item 16, 2026-12-07)
usage: bgb_dj_preset_flag.py ROM OUTDIR      (BGB under wine through tools/jp/bgb_run.py; BGB_DIR points to BGB)
A copy of the ROM with the seven entries of MainMenu_ItemModeTbl (07:7804) set to $1F (D.J.) opens D.J. from the main menu; the copy is
written in OUTDIR and not kept. From a blank save: factory song 1, an edit (SOUND I, A held + Down), B, B, the save panel (A), the quit
panel (A); then on the title (a saved tune: flag 1, source 2), factory song 1 again; then B back to the title. Prints the flag and the
byte at $C059 (the byte after the 89-byte preset copy at $C000) at each stop.
Result 2026-12-07: 01 on the title, 00 after the preset load (= $C059), 01 again on the title: the slip is real and harmless."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import bgb_run
rom_in, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
rom = bytearray(open(rom_in, 'rb').read()); o = 7 * 0x4000 + 0x3804
rom[o:o + 7] = bytes([0x1F] * 7); open(os.path.join(out, 'dj.gb'), 'wb').write(rom)
open(os.path.join(out, 'blank.sav'), 'wb').write(b'\xff' * 0x20000)
START = 'A:4:200,A:4:200,A:4:300,A:4:100,A:4:300'                          # main menu > D.J. title > source 0 > song 1 > performer > performance
SAVE = 'Select:4:150,A+Down:40:30,B:4:250,B:4:300,A:4:200,A:4:400'           # an edit, back, leave: save panel A, quit panel A, the title
PRESET = 'Left:4:30,Left:4:30,A:4:100,A:4:100,A:4:300'                      # source 2 > 0, song 1, performer: the preset is loaded
for tag, s in (('title, a tune saved', START + ',' + SAVE), ('after factory song 1', START + ',' + SAVE + ',' + PRESET),
               ('title again', START + ',' + SAVE + ',' + PRESET + ',B:4:400')):
    seq = [(x.split(':')[0], int(x.split(':')[1]), int(x.split(':')[2])) for x in s.split(',')]
    r = bgb_run.run(os.path.join(out, 'dj.gb'), os.path.join(out, 'blank.sav'), os.path.join(out, tag.replace(' ', '_').replace(',', '')), seq, free=800, timeout=900)
    w = r['st'].get('WRAM', b'')
    print('%-22s mode %02X state %02X  wSavedTunePresent %02X  $C059 %02X  source %02X' % (tag, r['mode'], r['state'], w[0x19D2], w[0x59], w[0x19D5]), flush=True)
