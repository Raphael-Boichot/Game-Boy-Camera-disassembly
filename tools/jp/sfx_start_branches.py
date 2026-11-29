#!/usr/bin/env python3
"""Which sound requests run the two unexplained pieces of Snd_Sfx_Start (1F:520A): `1F:522A-522B` (pop hl ; ret: the end for a channel
without a busy flag) and `1F:5234-523B` (the busy flag of the slot whose E = $75 at that point) (2026-11-29, owner: "go as you proposed";
docs §16.17).

  tools/jp/sfx_start_branches.py [--report roms/jp_rev_a/experiments/forced/sfx_start_branches.csv]      (GBCAM_ROM = the Japanese ROM)

Snd_Sfx_Start compares E (the low byte of the slot pointer after it has stored the id and cleared the counters) with $65, $75 and $7D and
sets the busy flag of the music track the SFX takes over (track 1 for $65, track 3 for $75, track 4 for $7D); any other E returns through
522A. In the core: a factory save, power-on, A = the main menu; then, from that snapshot, each id 1-$FF of each SFX mailbox (sfx1 $DD60,
sfx3 $DD70, sfx4 $DD78) written once (the request the game's request routines write; a poke, so the run is forced, evidence I for reach),
120 frames, and the bytes of 522A, 522C, 5234 and 523C executed. Writes one row per (mailbox, id) that runs Snd_Sfx_Start.
"""
import argparse, csv, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(); ap.add_argument('--report', default=os.path.join(os.path.dirname(os.path.dirname(HERE)), 'roms', 'jp_rev_a', 'experiments', 'forced', 'sfx_start_branches.csv')); a = ap.parse_args()
import lib; from lib import g
def o(ad): return 0x1F * 0x4000 + ad - 0x4000
def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)
g.set_organic(1); g.reset(factory_sram()); g.run(500); g.keys(g.A); g.run(4); g.keys(0); g.run(400); snap = g.snapshot()
SITES = {'start': 0x520A, 'ret_522A': 0x522A, 'track1_522C': 0x522C, 'track3_5234': 0x5234, 'track4_523C': 0x523C}
rows = []
for box, ad in (('sfx1', 0xDD60), ('sfx3', 0xDD70), ('sfx4', 0xDD78)):
    for i in range(1, 0x100):
        g.restore(snap); g.L.gb_cov_clear(); g.poke(ad, i); g.run(120); ex = g.cov_exec()
        hit = {k: int(ex[o(v)] != 0) for k, v in SITES.items()}
        if hit['start']: rows.append(dict(mailbox=box, id='%02X' % i, **hit))
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator='\n'); w.writeheader(); w.writerows(rows)
for k in SITES:
    if k != 'start': print('%-12s run by: %s' % (k, ' '.join('%s %s' % (r['mailbox'], r['id']) for r in rows if r[k]) or 'none'))
print('sfx_start_branches: %d requests ran Snd_Sfx_Start -> %s' % (len(rows), a.report))
