#!/usr/bin/env python3
"""The exchanges of tools/jp/link_capture_replay.py (the capture of two real cameras played again) in two linked BGB instances.

  tools/jp/link_capture_replay_bgb.py JP.gb [--out link_protocol/real_datalogs/capture_replay_bgb.csv] [--work DIR] [--only 1,2,...]

Each of the 15 exchanges is one pair of BGB, from power-on, with the saves that the two cameras of the core hold just before it; the keys are those of
the core. The 180-frame deadline of a page of thumbnails is switched off in a copy of the ROM (07:4ACE `dec [hl]` -> `nop`): a page takes 174-178
frames on real cameras, and more than 180 between two BGB. BGB logs, with watchpoints, every step of the transfer counters ($DA9A-$DA9F) and of the
travel counters F12-F14 (written by 02:465E-4684 in the link buffer $CF12-$CF14). One row per exchange: BGB beside the core."""
import argparse, csv, os, re, shutil, subprocess, sys, tempfile, concurrent.futures as cf
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE)); sys.path.insert(0, HERE)
os.environ.setdefault('BGB_HF', '-headless'); os.environ.setdefault('BGB_DIR', '/home/claude/bgbx'); import bgb_run, time
from link_host import KEY
ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument('rom')
ap.add_argument('--out', default=os.path.join(REPO, 'link_protocol', 'real_datalogs', 'capture_replay_bgb.csv')); ap.add_argument('--work', default=''); ap.add_argument('--only', default=''); ap.add_argument('--slack', default='60'); a = ap.parse_args()
W = os.path.abspath(a.work or tempfile.mkdtemp(prefix='linkbgb_')); os.makedirs(W, exist_ok=True); ROM = os.path.join(W, 'nodeadline.gb'); CORE = [sys.executable, os.path.join(HERE, 'link_capture_replay.py'), ROM, '--work', W]
WP = 'DA9A-DA9F//w/CNT %pc% %a%,CF12-CF14//w/HOP %pc% %hl% %a%,D5CF//w/STATE %(d5ce)% %a%'
def start(n, u, link):
    d = os.path.join(W, 'bgb_%02d%s' % (n, u)); shutil.rmtree(d, ignore_errors=True); shutil.copytree(os.environ['BGB_DIR'], d); lf = os.path.join(d, 'debugmsg.txt'); p = os.path.join(W, 'x%02d_%s' % (n, u))
    if os.path.exists(lf): os.remove(lf)
    B = {v: bgb_run.BIT[k] for k, v in KEY.items()}; open(p + '.dem', 'wb').write(bytes(B.get(x, 0) for x in open(p + '.keys', 'rb').read())); shutil.copy(p + '.sav', p + '_in.sav')
    cmd = ['xvfb-run', '-a', 'wine', d + '/bgb.exe', os.environ['BGB_HF'], '-nowarn', '-nowriteini', '-nobattsave', '-ini', d + '/bgb.ini', '-rom', ROM, '-demoplay', p + '.dem', '-stateonexit', p + '.sna', '-screenonexit', p + '.bmp',
           '-loadbatt', p + '_in.sav', '-setting', 'DebugMsgFile=1', '-setting', 'SystemMode=0', '-wp', WP] + link
    return subprocess.Popen(cmd, env=dict({k: v for k, v in os.environ.items() if k != 'TMPDIR'}, WINEDEBUG='-all', WINEPREFIX='/root/wineprefix'), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
def one(n):
    """exchange n -> its row"""
    core = os.path.join(W, 'core_%02d.csv' % n); subprocess.check_call(CORE + ['--exchange', str(n), '--out', core, '--demos', '--slack', a.slack], stdout=subprocess.DEVNULL); c = list(csv.DictReader(open(core)))[-1]
    p = start(n, 'P', ['-listen', '127.0.0.1:%d' % (8770 + n)]); time.sleep(4); q = start(n, 'Q', ['-connect', '127.0.0.1:%d' % (8770 + n)]); row = [n, c['leader'], c['leader_choice']]; hop = ''
    for x in (p, q): x.wait(timeout=600)
    for u in 'PQ':
        w = bgb_run.read_state(os.path.join(W, 'x%02d_%s.sna' % (n, u)))['WRAM']; row += [c['core_%s_after' % u], bytes(w[0x1A9A:0x1AA0]).hex()]
        L = open(os.path.join(W, 'bgb_%02d%s' % (n, u), 'debugmsg.txt'), errors='replace').read(); h = re.findall(r'HOP 46[67][0-9A-F] CF1[2-5] ([0-9A-F]{2})|HOP 468[0-9A-F] CF14 ([0-9A-F]{2})', L)
        if len(h) >= 3: hop = ''.join(x or y for x, y in h[:3]).lower()
    row += [c['core_F12_F14_stored'], hop]; return row + ['yes' if row[3] == row[4] and row[5] == row[6] and row[7] == row[8] else 'NO']
b = bytearray(open(a.rom, 'rb').read()); assert b[0x1CACE] == 0x35; b[0x1CACE] = 0; open(ROM, 'wb').write(b)
subprocess.check_call(CORE + ['--out', os.path.join(W, 'core.csv')], stdout=subprocess.DEVNULL)
with cf.ThreadPoolExecutor(2) as ex:
    rows = []
    for r in ex.map(one, [int(x) for x in a.only.split(',')] if a.only else range(1, 16)): rows.append(r); print(*r, flush=True)
if not a.only:
    with open(a.out, 'w', newline='') as f: w = csv.writer(f, lineterminator='\n'); w.writerow('exchange,leader,leader_choice,core_P_DA9A_DA9F,bgb_P_DA9A_DA9F,core_Q_DA9A_DA9F,bgb_Q_DA9A_DA9F,core_F12_F14_stored,bgb_F12_F14_stored,same'.split(',')); w.writerows(rows)
print('link_capture_replay_bgb: %d of %d exchanges equal' % (sum(r[-1] == 'yes' for r in rows), len(rows)))
