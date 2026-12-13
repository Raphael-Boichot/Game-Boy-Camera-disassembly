#!/usr/bin/env python3
"""Fallback for print_border.py when the BGB printer link stalls (sandbox of 2026-11-29: BGB drops the link after the handshake, also with
tools/jp/bgb_print_options.py): the same print in the core (coverage/src/gbcov.c, real-trace printer model), the bytes the printer received
fed to the project's printer decoder (tools/jp/bgb_printer.Printer), which writes the pages.

  print_border_core.py BASE.sav OUTDIR VALUE [VALUE ...]     -> OUTDIR/<value>/page_NN.png, result.json
Evidence: C (core). The core draws no screen; the printed page is built from the bytes the game sends, which is the game's own output.
One process per value (the core keeps a static across resets, docs §16.6 row 1).
"""
import ctypes, json, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(REPO, 'tools', 'jp')); sys.path.insert(0, os.path.join(REPO, 'tools'))
os.environ.setdefault('GBCAM_ROM', '/root/work/roms/pocketcamera_jp.gb')
ALBUM = [('A', 4, 200), ('Left', 4, 60), ('A', 4, 200), ('A', 4, 120), ('A', 4, 120), ('A', 4, 120), ('Up', 4, 60), ('A', 4, 200)]
PRINT = ALBUM + [('A', 4, 100)]          # the path of print_border.py
SHORT = dict(A='A', B='B', Left='L', Right='R', Up='U', Down='D', Select='s', Start='S')

if len(sys.argv) > 4:
    for v in sys.argv[3:]: subprocess.run([sys.executable, __file__, sys.argv[1], sys.argv[2], v])
    sys.exit(0)
base, outdir, val = sys.argv[1], sys.argv[2], int(sys.argv[3], 0)
import lib; from lib import g
import glitch_save as GS
from bgb_printer import Printer
out = os.path.join(outdir, '%02X' % val); os.makedirs(out, exist_ok=True)
b = bytearray(open(base, 'rb').read())
for n in range(1, 31): GS.set_tag_byte(b, n, 0x54, val)
g.L.gb_printer_model(1); g.set_organic(1); g.reset(bytes(b)); g.L.gb_attach_printer(1); g.L.gb_printer_inject_clear()
g.keys(0); g.run(250 + 400)
for k, h, w in PRINT:
    g.keys(lib.KEY[SHORT[k]]); g.run(h); g.keys(0); g.run(w)
g.run(3000)
N = 65536; t = (ctypes.c_uint64 * N)(); st = (ctypes.c_uint8 * N)(); tx = (ctypes.c_uint8 * N)()
n = g.L.gb_printer_tlog(t, st, tx, N)
p = Printer(out)
for i in range(min(n, N)): p.xfer(tx[i])
res = dict(value='%02X' % val, end='%02X:%02X' % lib.cur(), pc='%04X' % g.L.gb_pc() if hasattr(g.L, 'gb_pc') else None,
           printer_bytes=n, packets=len(p.log), pages=len(p.pages))
json.dump(res, open(os.path.join(out, 'result.json'), 'w'), indent=1); print(res)
