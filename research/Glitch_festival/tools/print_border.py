#!/usr/bin/env python3
"""Print a photo whose border byte (tag F54) is out of range, in BGB with the project's Game Boy Printer helper on the link.

  print_border.py BASE.sav OUTDIR --values 0x00,0x13,... [--rom jp]      (three jobs at a time, one BGB folder and one port each)

Path (Japanese ROM, the one of tools/jp/bgb_print_options.py): main menu, VIEW (Left), album, photo 1, photo menu, PRINT (Up),
preview 1C:03, then A = print. The print code takes the border through Photo_LoadBorder_Far (02:4E31) and
Border_FillPrintSource (08:50F6), which copies the 6-byte entry at Border_SrcTbl + (6n mod 256) into the printer's source tables.
OUTDIR/<value>/ gets page_NN.png, printer_log.json, run.bmp (the screen at the end) and job.json (end mode:state, PC, page count).
"""
import argparse, json, os, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(REPO, 'tools', 'jp')); sys.path.insert(0, os.path.join(REPO, 'tools'))
ALBUM = [('A', 4, 200), ('Left', 4, 60), ('A', 4, 200), ('A', 4, 120), ('A', 4, 120), ('A', 4, 120), ('Up', 4, 60), ('A', 4, 200)]
PRINT = ALBUM + [('A', 4, 100)]
ROMS = dict(jp='/root/work/roms/pocketcamera_jp.gb')

ap = argparse.ArgumentParser(); ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--values', default='0x00')
ap.add_argument('--rom', default='jp'); ap.add_argument('--one'); ap.add_argument('--port', type=int, default=8811); ap.add_argument('--tail', type=int, default=2400)
a = ap.parse_args(); rom = ROMS[a.rom]; os.environ['GBCAM_ROM'] = rom
os.environ.setdefault('BGB_HF', '-headless'); os.environ.setdefault('PRN_SYNC3_PERIOD', '0.002')   # linked runs in this sandbox: docs §17.1

if a.one:
    import bgb_run, glitch_save as GS
    from bgb_printer import PrinterServer
    v = int(a.one, 0); out = os.path.join(a.out, '%02X' % v); os.makedirs(out, exist_ok=True)
    b = bytearray(open(a.base, 'rb').read())
    for n in range(1, 31): GS.set_tag_byte(b, n, 0x54, v)
    sav = os.path.join(out, 'border_%02X.sav' % v); open(sav, 'wb').write(bytes(b))
    demo, core_end, _ = bgb_run.core_demo(PRINT, bytes(b), printer=1, tail=a.tail)
    mine = '/home/claude/bgbgf%d' % (a.port % 100)
    if not os.path.isdir(mine): shutil.copytree('/home/claude/bgbx', mine)
    bgb_run.BGB = mine
    srv = PrinterServer(a.port, out).start()
    try: r = bgb_run.run(rom, sav, out + '/run', PRINT, demo=demo, extra=['-setting', 'SystemMode=0', '-connect', '127.0.0.1:%d' % a.port], timeout=1500)
    finally: srv.stop()
    res = dict(value='%02X' % v, core_end='%02X:%02X' % core_end, bgb_end='%02X:%02X' % (r['mode'], r['state']) if r['mode'] is not None else '',
               pc=r['pc'] and '%04X' % r['pc'], pages=len(srv.pr.pages), packets=len(srv.pr.log))
    for f in ('run.dem', 'run.sna', 'run.sav'):
        if os.path.exists(os.path.join(out, f)): os.remove(os.path.join(out, f))
    json.dump(res, open(os.path.join(out, 'job.json'), 'w'), indent=1); print(res, flush=True); sys.exit(0)

vals = a.values.split(','); procs = []
for i, v in enumerate(vals):
    procs.append(subprocess.Popen([sys.executable, __file__, a.base, a.out, '--rom', a.rom, '--one', v, '--port', str(a.port + i % 3), '--tail', str(a.tail)]))
    if len(procs) == 3:
        for p in procs: p.wait()
        procs = []
for p in procs: p.wait()
