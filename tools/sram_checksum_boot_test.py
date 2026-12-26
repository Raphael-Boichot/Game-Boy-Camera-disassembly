#!/usr/bin/env python3
"""What the boot does with a damaged SRAM block: the rules of docs §23, tested one block and one fault at a time.

  tools/sram_checksum_boot_test.py --jp J [--us U] [--gold G] [--kitty K] [--check] [--bgb]

A save with every block valid and filled is written for the ROM (two photos, owner, settings, calibration record), one fault is put in it,
the ROM boots to its title screen with no key, and the SRAM is compared with the save before the fault. The core (coverage/src/gbcov) runs
every case; --bgb runs the Japanese cases in BGB too (BGB_DIR) and fails if one outcome differs from the core's.
Faults: main = one byte of the first copy changed; echo = one byte of the second copy; both = one byte in each;
  signature = one letter of "Magic" changed in both copies, the checksums recomputed; differ = both copies valid, with different data;
  swap = two unequal data bytes exchanged in both copies, the checksums left alone (sum and XOR do not depend on the order);
  late = one byte of the first copy changed, one letter of "Magic" changed in the second and its checksum recomputed; late, boot 2 = the same save
  after a second power-on (the first one copies the bad "Magic" over the good one, docs §23.8).
Outcome of each copy: kept (the bytes put in the save), = main / = echo (rebuilt from the other copy), reset (the default block).
Writes roms/jp_rev_a/experiments/sram_checksums/boot_faults.csv; --check compares it.
"""
import argparse, csv, io, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
OUT = os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'sram_checksums', 'boot_faults.csv')
FRAMES = 900
MAGIC = b'Magic'
# name: first copy, second copy, bytes summed ("Magic" included)
BLOCKS = {'photo tag': (0x2F00, 0x2F5C, 0x5A), 'settings': (0x1000, 0x10D9, 0xD7), 'photo vector': (0x11B2, 0x11D7, 0x23),
          'owner': (0x2FB8, 0x2FD1, 0x17), 'calibration': (0x4FF2, 0x11FF2, 12)}
KITTY_BLOCKS = {k: v for k, v in BLOCKS.items() if k != 'settings'}
VECTOR = bytes.fromhex('7E7D7D807D7C7D7B7C7B796A')                          # a real camera's (docs §18.13)
DEFAULT_VECTOR = bytes.fromhex('7E7F7F7F7E7D7E7E7D7E7D6A')

def ck(d, cal=False):
    s = x = 0
    for b in d: s += b; x ^= b
    return bytes([(s + 0x0D) & 255, (x + 0x23) & 255]) if cal else bytes([(s + 0x4E) & 255, x ^ 0x54])
def sign(sv, off, n, cal=False): sv[off + n:off + n + 2] = ck(sv[off:off + n], cal)

def base_save(blank, kitty):
    '''blank = what the ROM makes of a cleared SRAM; then two photos, an owner, scores or counters, a calibration record'''
    sv = bytearray(blank)
    for s in (0, 1):
        o = 0x2000 + 0x1000 * s
        for i in range(0xF00): sv[o + i] = (i * 7 + s * 31 + 1) & 255
        sv[o + 0xF00:o + 0xF04] = bytes([0x12, 0x54, 0x77, 0x56]); sv[o + 0xF04:o + 0xF08] = bytes([0x57, 0x58, 0x59, 0x5A + s])
        sign(sv, o + 0xF00, 0x5A); sv[o + 0xF5C:o + 0xFB8] = sv[o + 0xF00:o + 0xF5C]
    sv[0x11B2:0x11B4] = bytes([0, 1]); sign(sv, 0x11B2, 0x23); sv[0x11D7:0x11FC] = sv[0x11B2:0x11D7]
    sv[0x2FB8:0x2FBC] = bytes([0x12, 0x54, 0x77, 0x56]); sv[0x2FBC:0x2FBF] = bytes([0x57, 0x58, 0x59])
    sign(sv, 0x2FB8, 0x17); sv[0x2FD1:0x2FEA] = sv[0x2FB8:0x2FD1]
    if kitty: sv[0x1000] = 2; sv[0x100A:0x100D] = b'\x99\x99\x99'; sv[0x1011] = 1; sv[0x11FC:0x11FC + 0x690] = b'\x5A' * 0x690   # name card made, its photos
    else:
        sv[0x10BB] = 2; sv[0x10C6] = 0x50; sign(sv, 0x1000, 0xD7); sv[0x10D9:0x11B2] = sv[0x1000:0x10D9]
    for o in (0x4FF2, 0x11FF2): sv[o:o + 12] = VECTOR; sign(sv, o, 12, True)
    return sv

def fault(sv, blk, kind):
    a, b, n = blk; cal = n == 12; s = bytearray(sv)
    if kind in ('main', 'both'): s[a + 1] ^= 0x10
    if kind in ('echo', 'both'): s[b + 2] ^= 0x20
    if kind == 'signature':
        for o in (a, b): s[o + n - 1] ^= 1; sign(s, o, n)
    if kind.startswith('late'): s[a + 1] ^= 0x10; s[b + n - 1] ^= 1; sign(s, b, n)
    if kind == 'differ': s[b + 1] ^= 0x10; sign(s, b, n, cal)
    if kind == 'swap':
        for o in (a, b):
            i, j = next((i, i + 1) for i in range(n - 6) if s[o + i] != s[o + i + 1]); s[o + i], s[o + j] = s[o + j], s[o + i]
    return s
KINDS = ('none', 'main', 'echo', 'both', 'signature', 'differ', 'swap', 'late', 'late, boot 2')
def cases(blocks): return [('none', 'none')] + [(b, k) for b in blocks for k in KINDS[1:] if not (b == 'calibration' and k in ('signature', 'late', 'late, boot 2'))]

def outcome(blocks, name, put, got, blank, wram_vec):
    '''(first copy, second copy, what else changed) after the boot'''
    ign = set(range(0x1000)) | {0x2FFF}                                      # the sensor buffer and the RNG seed: written at every boot
    res = []
    rng = []
    if name != 'none':
        a, b, n = blocks[name]; L = n + 2
        for o, other, lab in ((a, b, '= echo'), (b, a, '= main')):
            g, p = got[o:o + L], put[o:o + L]
            res.append('kept' if g == p else lab if g == put[other:other + L] else 'reset' if g == blank[o:o + L] else 'other')
        rng = [(a, a + L), (b, b + L)]
    else: res = ['kept', 'kept']
    ch = [x for x in range(0x20000) if put[x] != got[x] and x not in ign and not any(s <= x < e for s, e in rng)]
    ex = []
    P = ((0x2000, 0x2F00, 'photo 1 zeroed'), (0x11B2, 0x11FC, 'slot 1 freed in the vector'), (0x11FC, 0x188C, 'name card photos zeroed'))
    left = set(ch)
    for s, e, t in P:
        h = {x for x in ch if s <= x < e}
        if h: ex.append(t); left -= h
        if h and t == 'photo 1 zeroed' and any(got[s:e]): ex.append('NOT all zero')
        if h and s == 0x11B2 and (got[s], got[s + 1]) != (0xFF, 1): ex.append('UNEXPECTED vector')
    if 0x2FD1 <= min(left, default=0) and max(left, default=0) < 0x2FF6: ex.append('echo copied 12 bytes too far'); left = set()
    if left: ex.append('%d other bytes changed from %05X' % (len(left), min(left)))
    if name == 'calibration':
        ex.append('camera uses %s' % ('its own vector' if wram_vec == VECTOR else 'the default vector' if wram_vec == DEFAULT_VECTOR else
                                      'the vector of the save' if wram_vec == bytes(put[0x4FF2:0x4FFE]) else 'another vector'))
    return res + ['; '.join(ex)]

def worker(tag, rom, bgb):
    sys.path.insert(0, os.path.join(REPO, 'coverage', 'src')); import gbcov as G
    kitty = tag == 'kitty'; blocks = KITTY_BLOCKS if kitty else BLOCKS; vec = 0xDA39 if kitty else 0xD5B5
    G.load_rom(rom)
    def core(sv):
        G.reset(bytes(sv)); G.run(FRAMES); return bytearray(bytes(G.sram())[:0x20000]), bytes(G.peek(vec + i) for i in range(12))
    blank = core(bytes(0x20000))[0]; base = base_save(blank, kitty); w = csv.writer(sys.stdout, lineterminator='\n')
    if not bgb:
        for b, k in cases(blocks):
            put = base if b == 'none' else fault(base, blocks[b], k); got, v = core(put)
            if k.endswith('boot 2'): got, v = core(got)
            w.writerow([tag, b, k] + outcome(blocks, b, put, got, blank, v))
        if kitty:                                                          # the counters: signature only
            for k, off in (('data', 0x1002), ('signature', 0x1016)):
                put = bytearray(base); put[off] ^= 1; got, v = core(put)
                w.writerow([tag, 'counters', k, 'kept' if got[0x1000:0x1017] == put[0x1000:0x1017] else 'reset' if got[0x1000:0x1017] == blank[0x1000:0x1017] else 'other', 'no echo',
                            'name card photos zeroed; ID card reset' if got[0x2FB8:0x2FD1] == blank[0x2FB8:0x2FD1] and not any(got[0x11FC:0x188C]) else ''])
        return
    sys.path.insert(0, os.path.join(HERE, 'jp')); import bgb_run
    with tempfile.TemporaryDirectory() as d:
        for i, (b, k) in enumerate(cases(blocks)):
            put = base if b == 'none' else fault(base, blocks[b], k); p = os.path.join(d, 'c%d_in.sav' % i); open(p, 'wb').write(put)
            st = bgb_run.run(rom, p, os.path.join(d, 'c%d' % i), [], free=FRAMES - 250)['st']
            if k.endswith('boot 2'):
                open(p, 'wb').write(st['SRAM'][:0x20000]); st = bgb_run.run(rom, p, os.path.join(d, 'c%db' % i), [], free=FRAMES - 250)['st']
            w.writerow([tag, b, k] + outcome(blocks, b, put, bytearray(st['SRAM'][:0x20000]), blank, bytes(st['WRAM'][vec - 0xC000:vec - 0xC000 + 12])))

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); [ap.add_argument('--' + t) for t in ('jp', 'us', 'gold', 'kitty')]
    ap.add_argument('--check', action='store_true'); ap.add_argument('--bgb', action='store_true'); ap.add_argument('--worker'); a = ap.parse_args()
    if a.worker: worker(a.worker, getattr(a, a.worker), a.bgb); sys.exit()
    def start(t, *x): return subprocess.Popen([sys.executable, os.path.abspath(__file__), '--worker', t, '--' + t, getattr(a, t)] + list(x), stdout=subprocess.PIPE, text=True)
    def result(p):
        t = p.communicate()[0]
        if p.returncode: sys.exit('sram_checksum_boot_test: a worker failed')
        return t
    tags = [t for t in ('jp', 'us', 'gold', 'kitty') if getattr(a, t)]; ps = [start(t) for t in tags]; txt = {t: result(p) for t, p in zip(tags, ps)}
    new = 'rom,block,fault,first_copy,second_copy,also\n' + ''.join(txt[t] for t in tags)
    if a.bgb:
        j = result(start('jp', '--bgb')); d = [x for x in zip(j.splitlines(), txt['jp'].splitlines()) if x[0] != x[1]]
        print('BGB: %d cases, %d differ from the core' % (len(j.splitlines()), len(d))); [print(' BGB ', x, '\n core', y) for x, y in d]
        if d: sys.exit(1)
    if a.check:
        old = [l for l in open(OUT, encoding='utf-8').read().splitlines() if l.split(',')[0] in tags + ['rom']]
        if old != new.splitlines(): sys.exit('sram_checksum_boot_test: boot_faults.csv is not what the ROMs do today')
        print('sram_checksum_boot_test: fresh, %d cases' % (len(old) - 1)); sys.exit()
    if len(tags) < 4: print(new); sys.exit('not written: the file holds the four ROMs')
    os.makedirs(os.path.dirname(OUT), exist_ok=True); open(OUT, 'w', encoding='utf-8').write(new); print(new)
