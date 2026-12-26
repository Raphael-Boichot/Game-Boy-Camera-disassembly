#!/usr/bin/env python3
"""Boot damaged saves in the real BGB and count those that do not reach the title screen (docs §8, "Booting damaged saves").

usage: bgb_boot_fuzz.py ROM BASE.sav OUTDIR [--n 200] [--seed 1] [--workers 4] [--seconds 60] [--only FAMILY[,FAMILY]] [--retry CSV]
  BASE.sav  a used save without a real photo: tools/jp/make_synthetic_unlocked_save.py JP.gb BASE.sav (30 photos, every block valid)
  --n       saves per family; --seconds  emulated seconds given to a save before it counts as "title not reached"
  --retry   run again only the saves of a results CSV that did not reach the title (use a longer --seconds)
Writes OUTDIR/results.csv (one row per save, appended as the runs finish: a rerun of the same command resumes) and keeps the save, the
picture and the BGB state of every save that did not reach the title in OUTDIR/failed/.

A save is a function of (family, index, seed): build() makes the same bytes again. No key is pressed before the title.
Stages, seen by logging execution watchpoints, times from BGB's %TOTALCLKS% (2,097,152 per emulated second):
  power   00:0150  Boot_ColdStart            check   02:442C  Sram_ValidateAll_Far (block checks and repairs)
  camera  0A:6A52  Cam_BootSelfTest_Entry    factory 0A:6B73  Cam_FactoryCalibration (blank record; it ends on a loop, power cycle needed)
  stored  0A:6BDB  Cam_FactoryCalibration_EndLoop, BGB stops there and the save it left is booted again
  copyr   08:724F  copyright screens         title   08:7445  Mode19_State03_TitleWait, the title screen waits for a key
Then Start is pressed once a second, and BGB stops on the first state handler of the main menu (MENU below): "menu".
Families (what is written over the base save):"""
import sys, os, random, csv, json, shutil, argparse, subprocess, collections
from concurrent.futures import ThreadPoolExecutor
import threading
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.insert(0, os.path.dirname(HERE))
import bgb_run
from sram_analyze import ck, MAGIC, blk_ok
CLK = 2097152
# the 34 blocks of docs §3: name, offset of the first copy, offset of the echo, bytes covered by the checksum ('Magic' included)
BLOCKS = [('settings', 0x1000, 0x10D9, 0xD7), ('vector', 0x11B2, 0x11D7, 0x23), ('owner', 0x2FB8, 0x2FD1, 0x17)] + \
         [('tag%02d' % (s + 1), 0x2F00 + s * 0x1000, 0x2F5C + s * 0x1000, 0x5A) for s in range(30)]
CAL = (0x4FF2, 0x11FF2)                                   # calibration vector, 12 bytes + 2, and its echo (another rule, §6)
FAMILIES = dict(
    noise='the 128 KB random: no valid checksum anywhere',
    noise_signed='the 128 KB random, then Magic and a right checksum on both (equal) copies of the 33 blocks and of the calibration record',
    noise_split='as noise_signed, but the two copies of each block hold different random data, each with a right checksum',
    one_copy='1 to 34 blocks: one of the two copies damaged, checksum left wrong (the repair from the other copy)',
    both_copies='1 to 34 blocks: both copies damaged, checksums left wrong (the block is reset)',
    no_magic='1 to 33 blocks: the word Magic damaged in both copies',
    mixed='each of the 34 blocks draws its own state: intact, first copy bad, echo bad, both bad, random data with right checksums, copies that differ',
    bit_flips='1 to 100,000 single bits flipped anywhere in the 128 KB, checksums not corrected',
    burst='one run of 16 bytes to 64 KB overwritten with random bytes, 0x00 or 0xFF, checksums not corrected',
    calibration='only the calibration record: random with a wrong or a right checksum, copies that differ, one repeated value',
    pattern='each 4 KB page filled with a pattern (0x00, 0xFF, 0x55, 0xA5, alternating or counting bytes), or left as it is',
    shifted='the save moved by 1 to 4,095 bytes, or its 4 KB pages shuffled (a bad contact on an address line)')
__doc__ += ''.join('\n  %-12s %s' % kv for kv in FAMILIES.items())

def calrec(v):
    x = 0
    for c in v: x ^= c
    return bytes(v) + bytes([(sum(v) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
def cal_ok(b, o): return bytes(b[o:o + 14]) == calrec(b[o:o + 12])
def sign(b, off, n): b[off + n - 5:off + n] = MAGIC; b[off + n:off + n + 2] = ck(b, off, n)
def spoil(rng, b, off, n):
    """Damage 1 to n bytes of a copy; the checksum must end wrong (a random change can leave it right once in 65,536)"""
    for _ in range(rng.choice([1, 1, 2, 8, n])): b[off + rng.randrange(n)] ^= rng.randrange(1, 256)

def build(base, fam, i, seed):
    rng = random.Random('%s/%d/%d' % (fam, i, seed)); b = bytearray(base); note = ''
    def both_random(split):
        for name, p, e, n in BLOCKS:
            b[p:p + n] = rng.randbytes(n); sign(b, p, n)
            if split: b[e:e + n] = rng.randbytes(n); sign(b, e, n)
            else: b[e:e + n + 2] = b[p:p + n + 2]
        c = calrec(rng.randbytes(12)); b[CAL[0]:CAL[0] + 14] = c; b[CAL[1]:CAL[1] + 14] = calrec(rng.randbytes(12)) if split else c
    pairs = [(p, e, n + 2) for _, p, e, n in BLOCKS] + [(CAL[0], CAL[1], 14)]; names = [x[0] for x in BLOCKS] + ['calib']
    if fam in ('noise', 'noise_signed', 'noise_split'):
        b[:] = rng.randbytes(0x20000)
        if fam != 'noise': both_random(fam == 'noise_split')
    elif fam in ('one_copy', 'both_copies'):
        k = rng.choice([1, 1, 2, 3, 5, 10, 34]); pick = rng.sample(range(34), k); note = ' '.join(names[j] for j in pick)
        for j in pick:
            p, e, n = pairs[j]
            for o in ([rng.choice((p, e))] if fam == 'one_copy' else [p, e]): spoil(rng, b, o, n)
    elif fam == 'no_magic':
        k = rng.choice([1, 2, 5, 33]); pick = rng.sample(range(33), k); note = ' '.join(names[j] for j in pick)
        for j in pick:
            _, p, e, n = BLOCKS[j]
            for o in (p, e): b[o + n - 5 + rng.randrange(5)] ^= rng.randrange(1, 256)
    elif fam == 'mixed':
        st = []
        for j, (p, e, n) in enumerate(pairs):
            s = rng.choice(['ok', 'main', 'echo', 'both', 'signed', 'differ']); st.append(s)
            def fresh(o):
                if j == 33: b[o:o + 14] = calrec(rng.randbytes(12))
                else: b[o:o + n - 2] = rng.randbytes(n - 2); sign(b, o, n - 2)
            if s in ('main', 'both'): spoil(rng, b, p, n)
            if s in ('echo', 'both'): spoil(rng, b, e, n)
            if s == 'signed': fresh(p); b[e:e + n] = b[p:p + n]
            if s == 'differ': fresh(p); fresh(e)
        note = ' '.join(st[:3] + [st[33]])
    elif fam == 'bit_flips':
        k = int(10 ** rng.uniform(0, 5)); note = str(k)
        for _ in range(k): b[rng.randrange(0x20000)] ^= 1 << rng.randrange(8)
    elif fam == 'burst':
        n = int(16 * 4096 ** rng.random()); o = rng.randrange(0x20000 - n) if rng.random() < .5 else rng.choice([0x1000, 0x2F00, 0x4F00, 0x11F00]); f = rng.choice(['rnd', '00', 'FF'])
        n = min(n, 0x20000 - o); b[o:o + n] = rng.randbytes(n) if f == 'rnd' else bytes.fromhex(f) * n; note = '%05X+%d %s' % (o, n, f)
    elif fam == 'calibration':
        note = rng.choice(['bad', 'signed', 'differ', 'flat', 'near_blank'])
        if note == 'bad': b[CAL[0]:CAL[0] + 14] = rng.randbytes(14); b[CAL[1]:CAL[1] + 14] = rng.randbytes(14)
        else:
            if note == 'flat': v = [rng.choice([x for x in range(256) if x != 0xAA])] * 12
            elif note == 'near_blank': v = [0xAA] * 12; v[rng.randrange(12)] = rng.randrange(0xAA)
            else: v = rng.randbytes(12)
            c = calrec(bytes(v)); b[CAL[0]:CAL[0] + 14] = c; b[CAL[1]:CAL[1] + 14] = calrec(rng.randbytes(12)) if note == 'differ' else c
    elif fam == 'pattern':
        whole = rng.random() < .3; pats = [b'\x00', b'\xFF', b'\x55', b'\xA5', b'\x00\xFF', b'\x55\xAA', b'\xF0\x0F', bytes(range(256))]; w = rng.choice(pats)
        for pg in range(32):
            q = w if whole else rng.choice(pats + [None] * 4)
            if q: b[pg * 0x1000:(pg + 1) * 0x1000] = (q * 4096)[:4096]
        note = 'whole ' + w[:2].hex() if whole else 'pages'
    elif fam == 'shifted':
        if rng.random() < .5: k = rng.randrange(1, 4096); b[:] = b[k:] + b[:k]; note = 'by %d' % k
        else: o = list(range(32)); rng.shuffle(o); b[:] = b''.join(bytes(b[p * 0x1000:(p + 1) * 0x1000]) for p in o); note = 'pages'
    else: raise SystemExit('unknown family ' + fam)
    return bytes(b), note

def blocks_ok(b):
    """Blocks with (both copies right and equal, exactly one right or two that differ, none right); calibration apart (0-2 right copies, D = differ)"""
    c = [0, 0, 0]
    for _, p, e, n in BLOCKS:
        x, y = blk_ok(b, p, n), blk_ok(b, e, n); c[0 if x and y and b[p:p + n] == b[e:e + n] else 1 if x or y else 2] += 1
    x, y = cal_ok(b, CAL[0]), cal_ok(b, CAL[1])
    return '%d/%d/%d' % tuple(c), ('D' if x and y and b[CAL[0]:CAL[0] + 14] != b[CAL[1]:CAL[1] + 14] else str(x + y))

WP = {'power': '00:0150', 'check': '02:442C', 'camera': '0A:6A52', 'factory': '0A:6B73', 'stored': '0A:6BDB', 'copyr': '08:724F', 'title': '08:7445'}
MENU = ['07:7260', '07:72EA', '07:735B', '07:74A9']       # main-menu item handlers (Mode00_State01-04)
FIELDS = 'family index seed note seconds_given blocks_before calib_before result title_s check_ms camera_s mode_state pc photos blocks_after calib_after stored_s second_boot'.split()
def demo(seconds):
    n = int(seconds * 59.7275); d = bytearray(n)
    for f in range(600, n - 10, 60): d[f:f + 4] = b'\x08' * 4      # Start, from 10 s on
    return bytes(d)
def boot(rom, sav, prefix, dirn, seconds):
    """One power-on in BGB. Returns (dict stage -> clocks of the first hit, BGB result)"""
    log = os.path.join(dirn, 'debugmsg.txt')
    if os.path.exists(log): os.remove(log)
    dem, sna, bmp = prefix + '.dem', prefix + '.sna', prefix + '.bmp'
    open(dem, 'wb').write(demo(seconds)); open(prefix + '.sav', 'wb').write(sav)
    for f in (sna, bmp):
        if os.path.exists(f): os.remove(f)
    wps = ','.join('%s//x/%s %%totalclks%%' % (a, k) for k, a in WP.items())      # the parser keeps the first hit of each
    cmd = ['wine', os.path.join(dirn, 'bgb.exe'), '-hf', '-nowarn', '-nowriteini', '-nobattsave', '-ini', os.path.join(dirn, 'bgb.ini'), '-rom', rom, '-demoplay', dem,
           '-stateonexit', sna, '-screenonexit', bmp, '-loadbatt', prefix + '.sav', '-wp', wps, '-br', ','.join(MENU + [WP['stored']]), '-setting', 'DebugMsgFile=1']
    env = dict({k: v for k, v in os.environ.items() if k != 'TMPDIR'}, WINEDEBUG='-all', WINEPREFIX='/root/wineprefix')
    subprocess.run(cmd, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1800)
    t = {}
    if os.path.exists(log):
        for l in open(log, errors='replace'):
            p = l.split()
            if len(p) >= 2 and p[0] in WP and p[0] not in t: t[p[0]] = int(p[1], 16)
    st = bgb_run.read_state(sna) if os.path.exists(sna) else {}
    return t, st

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('rom'); ap.add_argument('base'); ap.add_argument('out'); ap.add_argument('--n', type=int, default=200); ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--workers', type=int, default=4); ap.add_argument('--seconds', type=float, default=120); ap.add_argument('--only'); ap.add_argument('--retry')
    a = ap.parse_args(); rom = os.path.abspath(a.rom); base = open(a.base, 'rb').read(); out = os.path.abspath(a.out); os.makedirs(out + '/failed', exist_ok=True)
    fams = a.only.split(',') if a.only else list(FAMILIES)
    jobs = [(f, i, a.seed) for i in range(a.n) for f in fams]
    if a.retry: jobs = [(r['family'], int(r['index']), int(r['seed'])) for r in csv.DictReader(open(a.retry)) if r['result'] not in ('title', 'menu')]
    res = out + '/results.csv'; done = set()
    if os.path.exists(res): done = {(r['family'], int(r['index']), int(r['seed'])) for r in csv.DictReader(open(res))}
    else: csv.writer(open(res, 'w', newline=''), lineterminator='\n').writerow(FIELDS)
    jobs = [j for j in jobs if j not in done]; lock = threading.Lock(); free = list(range(a.workers))
    for w in free:
        d = '%s/w%d' % (out, w); os.makedirs(d, exist_ok=True)
        for f in ('bgb.exe', 'bgb.ini'): shutil.copy(os.path.join(bgb_run.BGB, f), d)
    def job(j):
        with lock: w = free.pop()
        d = '%s/w%d' % (out, w)
        try:
            fam, i, seed = j; sav, note = build(base, fam, i, seed); t, st = boot(rom, sav, d + '/run', d, a.seconds)
            pc = int.from_bytes(st.get('PC', b'\0\0')[:2], 'little'); wr = st.get('WRAM', b'\0' * 0x2000); after = st.get('SRAM', b'')
            rel = lambda k: '%.3f' % ((t[k] - t.get('power', 0)) / CLK) if k in t else ''
            menu = 0x7260 <= pc <= 0x77AF and wr[0x15CE] == 0
            second = ''
            if 'stored' in t and len(after) >= 0x20000:     # power cycle after the factory calibration
                shutil.copy(d + '/run.bmp', '%s/failed/%s_%d_stored.bmp' % (out, fam, i))
                t2, st2 = boot(rom, after[:0x20000], d + '/run2', d, a.seconds); second = 'title' if 'title' in t2 else 'FAILED'
            r = 'no_run' if 'power' not in t else 'menu' if 'title' in t and menu else 'title' if 'title' in t else 'factory' if 'factory' in t else 'FAILED'
            bb, cb = blocks_ok(sav); ba, ca = blocks_ok(after[:0x20000]) if len(after) >= 0x20000 else ('', '')
            row = [fam, i, seed, note, a.seconds, bb, cb, r, rel('title'), round((t['camera'] - t['check']) / CLK * 1000) if 'camera' in t and 'check' in t else '',
                   round((t['copyr'] - t['camera']) / CLK, 3) if 'copyr' in t and 'camera' in t else '', '%02X:%02X' % (wr[0x15CE], wr[0x15CF]), '%04X' % pc, wr[0x1561], ba, ca, rel('stored'), second]
            with lock:
                csv.writer(open(res, 'a', newline=''), lineterminator='\n').writerow(row)
                if r != 'menu':
                    for x in ('sav', 'bmp', 'sna'):
                        if os.path.exists(d + '/run.' + x): shutil.copy(d + '/run.' + x, '%s/failed/%s_%d.%s' % (out, fam, i, x))
        except Exception as e: print('error', j, repr(e), flush=True)
        finally:
            with lock: free.append(w)
    with ThreadPoolExecutor(a.workers) as ex: list(ex.map(job, jobs))
    c = collections.Counter((r['family'], r['result']) for r in csv.DictReader(open(res)))
    print(sum(c.values()), 'saves', dict(collections.Counter(r['result'] for r in csv.DictReader(open(res)))))
if __name__ == '__main__': main()
