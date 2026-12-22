#!/usr/bin/env python3
"""The 161 block heads that the retrace of docs §17.7 left under "printer-only, not hit", looked for in BGB by the scenes they belong to.

  tools/jp/bgb_left_heads.py JP.gb OUTDIR [--only name,name] [--workers 3]

Their witness in the core happened to be a printer lineage, but few of them are printer code: they are the third boss of Space Fever II,
the factory calibration, the panorama and montage shots, the interval shot, the rotated four-photo print and the error exits of a print.
Each scene below is a list of keys from power-on on a synthetic camera (link_host.new_camera: no real photo); BGB plays it with a logging
breakpoint on every head of the list. Printer scenes talk to tools/jp/bgb_printer.py on the link; PRN_ERR makes it return an error status.
The Space Fever scene replays the keys that tools/jp/sf2_gameface.py ... search wrote (--sf2 FILE.json, with the camera save beside it).
Writes OUTDIR/<scene>.json and, with --merge, roms/jp_rev_a/experiments/bgb_retrace/left_heads.csv: head, routine, hit_in (the scenes),
note (NOTES: why a head was not hit).
"""
import argparse, bisect, csv, glob, json, multiprocessing, os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE)); sys.path.insert(0, HERE)
RETRACE = os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'bgb_retrace')
KEYS = dict(A='A', B='B', L='Left', R='Right', U='Up', D='Down', s='Select', S='Start')

def path(p, wait=300): return [(KEYS[t], 4, 60 if t in 'LRUD' else 120 if t == 's' else wait) for t in p.split()]
def idle(n): return [('-', 1, n)]

ALBUM = [('A', 4, 200), ('Left', 4, 60), ('A', 4, 200), ('A', 4, 120), ('A', 4, 120), ('A', 4, 120), ('Up', 4, 60), ('A', 4, 200)]   # to the print preview of photo 1
PRINT = [('A', 4, 60), ('A', 4, 100)]
PANO = path('A A D D A D D A R') + path('A ' * 9)                          # MAGIC, PANORAMA, the second kind, four shots kept
PICK = path('A A D D A D D A D A')                                            # MAGIC, PANORAMA, the print row: the four slots (horizontal)
MASK = path('A A D D A D A') + path('R ' * 7) + path('A')                  # MAGIC, MONTAGE, the eighth lens
# scene: (save, keys, free frames, printer, PRN_ERR)
SCENES = {
    'calibration': ('aa', idle(3000), 300, False, None),
    'panorama_shots': ('cam3', PANO, 400, False, None),
    'panorama_stock': ('unl', PICK + path('D D R U A') + idle(3000), 400, True, None),     # a stock picture (ROM) and an album photo (SRAM) in the first two slots
    'panorama_empty': ('unl', PICK + path('R A') + idle(3000), 400, True, None),           # four empty slots: blank pages, the printer still busy at the next packet
    'interval': ('cam29', path('A A D A D A A A A A') + idle(8000), 400, False, None),
    **{'mask%d' % n: ('cam3', MASK + path('s D ' + 'R ' * n + 'A A A') + idle(200) + path('A A') + idle(200), 400, False, None) for n in range(2, 9)},
    'print': ('cam3', ALBUM + PRINT + idle(3000), 400, True, None),
    'print_cancel': ('cam3', ALBUM + PRINT + [('B', 4, 10)] * 8 + idle(500), 400, True, None),
    **{'print_err_%02X' % st: ('cam3', ALBUM + PRINT + idle(2500), 400, True, 'inq:8:%02X:900' % st) for st in (0x80, 0x40, 0x20)},
    'print_busy': ('cam3', ALBUM + PRINT + idle(2500), 400, True, 'print:1:06:9'),          # "printing" already in the answer to PRINT
    'print_packet_error': ('cam3', ALBUM + PRINT + idle(2500), 400, True, 'data:3:10:1'),   # a data packet refused
    'parlor_run': ('cam3', [('A', 4, 150), ('A', 4, 150), ('Down', 4, 60), ('Right', 4, 60)] + [('A', 4, 150)] * 12 + [('A', 4, 60)], 400, False, None),   # RUN of the parlor, again and again: its second message is drawn by chance
    'live_dark': ('cam3', path('A A A') + path('U ' * 6) + idle(4000), 400, False, None),
    'live_bright': ('cam3', path('A A A') + path('D ' * 9) + idle(4000), 400, False, None),
}
NOTES = {
    'Cam_MainDispatch': "register set 0, for a very bright scene: BGB's sensor always gives the same picture, so the live view never gets there. Real cameras ran it: sensor/live_rows.csv and sensor/more_recordings/ hold the live rows of set 0, the $0010 floor of C included",
    'Cam_MainDispatch_EnterBand1': 'register set 0 to 1: same reason. Real cameras ran it: reg 1 = $20 then $E0 with C = $0048 in cam2_Normal_use.csv and cam2_Violent_exposure_change.csv (sensor/more_recordings/)',
    'Cam_MainDispatch_EnterBand0': 'register set 1 to 0: same reason. Real cameras ran it: reg 1 = $E0 then $20 with C = $001F in the same two recordings',
}

def heads(): return json.load(open(os.path.join(RETRACE, 'printer_only_result.json')))['not_hit']

def one(job):
    name, rom, out, port, sf2 = job
    os.environ['GBCAM_ROM'] = rom; os.environ.setdefault('BGB_HF', '-headless'); os.environ.setdefault('PRN_SYNC3_PERIOD', '0.002')
    mine = '/tmp/bgb_left_%s' % name
    shutil.rmtree(mine, ignore_errors=True); shutil.copytree(os.environ.get('BGB_SRC', '/home/claude/bgbx'), mine); os.environ['BGB_DIR'] = mine
    extra = ['-setting', 'SystemMode=0', '-setting', 'DebugMsgFile=1']; server = None; demo = None; keys = []
    if name == 'sf2': demo, save = sf2_demo(rom, sf2); free = 0; printer = False; err = None
    else:
        save, keys, free, printer, err = SCENES[name]; save = os.path.join(out, save + '.sav')
    if err: os.environ['PRN_ERR'] = err
    else: os.environ.pop('PRN_ERR', None)
    import bgb_run
    if demo is None:
        import lib
        lib.g.L.gb_printer_model(1); demo = bgb_run.core_demo(keys, open(save, 'rb').read(), free=free, printer=int(printer))[0]
    if printer:
        from bgb_printer import PrinterServer
        d = os.path.join(out, name); os.makedirs(d, exist_ok=True); server = PrinterServer(port, d).start(); extra += ['-connect', '127.0.0.1:%d' % port]
    r = bgb_run.run(rom, save, os.path.join(out, name + '_run'), [], demo=demo, br=','.join('%s///%s' % (h, h) for h in heads()), extra=extra, timeout=1500)
    log = [l.strip() for l in open(os.path.join(mine, 'debugmsg.txt'), errors='replace')] if os.path.exists(os.path.join(mine, 'debugmsg.txt')) else []
    want = set(heads()); hit = sorted({l for l in log if l in want})
    json.dump(dict(scene=name, end='%02X:%02X' % (r['mode'], r['state']), hit=hit), open(os.path.join(out, name + '.json'), 'w'), indent=1); shutil.rmtree(mine, ignore_errors=True)
    return name, '%02X:%02X' % (r['mode'], r['state']), len(hit)

def sf2_demo(rom, keyfile):
    """the demo of the Space Fever keys: one byte per V-Blank counted in the core, as sf2_gameface.py plays them"""
    import lib; from lib import g
    keys = [k for k, n in json.load(open(keyfile))['keys'] for _ in range(n)]; save = os.path.join(os.path.dirname(keyfile), 'face.sav')
    bits = {g.RIGHT: 16, g.LEFT: 32, g.UP: 64, g.DOWN: 128, g.A: 1, g.B: 2, g.SELECT: 4, g.START: 8}; g.set_organic(1); g.reset(open(save, 'rb').read()); dem = bytearray(1)
    for k in keys:
        v = g.L.gb_vblanks(); g.keys(k); g.run(1); dem += bytes([sum(x for m, x in bits.items() if k & m)]) * (g.L.gb_vblanks() - v)
    return bytes(dem), save

def merge(out):
    names = []
    for l in open(os.path.join(REPO, 'roms', 'jp_rev_a', 'pocketcamera_jp.sym')):
        m = re.match(r'([0-9A-Fa-f]{2}):([0-9A-Fa-f]{4}) (\w+)$', l)
        if m: names.append((int(m[1], 16), int(m[2], 16), m[3]))
    names.sort(); hits = {}
    for f in sorted(glob.glob(os.path.join(out, '*.json'))):
        d = json.load(open(f))
        if 'scene' in d:
            for h in d['hit']: hits.setdefault(h, []).append(d['scene'])
    left = 0
    with open(os.path.join(RETRACE, 'left_heads.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f, lineterminator='\n'); w.writerow(['head', 'routine', 'hit_in', 'note'])
        for h in heads():
            b, ad = int(h[:2], 16), int(h[3:], 16); i = bisect.bisect_right(names, (b, ad, '~')) - 1; left += h not in hits
            w.writerow([h, names[i][2], ' '.join(hits.get(h, [])[:4]), '' if h in hits else NOTES.get(names[i][2], '')])
    print('bgb_left_heads: %d heads, %d hit in BGB, %d not hit' % (len(heads()), len(heads()) - left, left))

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('out'); ap.add_argument('--only'); ap.add_argument('--workers', type=int, default=3)
    ap.add_argument('--sf2', help='sf2_gameface_keys.json'); ap.add_argument('--merge', action='store_true'); a = ap.parse_args()
    rom, out = os.path.abspath(a.rom), os.path.abspath(a.out); os.makedirs(out, exist_ok=True); os.environ['GBCAM_ROM'] = rom
    if a.merge: merge(out); sys.exit()
    from link_host import new_camera
    for n in (3, 29):
        p = os.path.join(out, 'cam%d.sav' % n)
        if not os.path.exists(p): new_camera(rom, p, n)
    p = os.path.join(out, 'unl.sav')       # 30 photos and the stock pictures, no real photo
    if not os.path.exists(p): subprocess.check_call([sys.executable, os.path.join(HERE, 'make_synthetic_unlocked_save.py'), rom, p])
    s = bytearray(open(os.path.join(out, 'cam3.sav'), 'rb').read())
    for o in (2 * 0x2000 + 0xFF2, 8 * 0x2000 + 0x1FF2): s[o:o + 12] = b'\xaa' * 12      # both calibration records blank: the camera calibrates at boot
    open(os.path.join(out, 'aa.sav'), 'wb').write(s)
    # a server of its own: otherwise every BGB waits for the last one to end. The printer scenes run one at a time: linked BGBs side by side stall
    subprocess.run(['wineserver', '-p'], env=dict(os.environ, WINEPREFIX='/root/wineprefix'), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    todo = [n for n in list(SCENES) + (['sf2'] if a.sf2 else []) if not a.only or n in a.only.split(',')]
    jobs = [(n, rom, out, 8820 + i, a.sf2 and os.path.abspath(a.sf2)) for i, n in enumerate(todo)]
    for linked, workers in ((False, a.workers), (True, 1)):
        with multiprocessing.Pool(workers, maxtasksperchild=1) as pool:
            for r in pool.imap_unordered(one, [j for j in jobs if (j[0] in SCENES and SCENES[j[0]][3]) == linked]): print('%-16s end %s  %d heads hit' % r, flush=True)
