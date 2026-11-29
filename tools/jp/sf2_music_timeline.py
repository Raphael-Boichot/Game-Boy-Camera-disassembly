#!/usr/bin/env python3
"""What music runs during each wave of Space Fever II: the key log of tools/jp/sf2_sound.py replayed in the core, the running song ($DD69)
and the wave ($D863) read every frame (2026-11-29, owner: "go as you proposed"; docs §16.24, the owner's "main theme" of song $32).

  tools/jp/sf2_music_timeline.py SAVE_DIR [--report roms/jp_rev_a/experiments/sf2/sf2_music_timeline.csv]      (GBCAM_ROM = the Japanese ROM)

SAVE_DIR holds the corpus root saves (the synthetic unlocking saves, unl_*.sav). Writes the runs of equal (song, wave, mode:state):
first frame, frames, song id ($00 = none), wave, mode:state. A log, not a listening test (owner rule: no ear review).
"""
import argparse, csv, glob, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(); ap.add_argument('savedir'); ap.add_argument('--report', default=os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'sf2', 'sf2_music_timeline.csv')); a = ap.parse_args()
import lib; from lib import g
for f in glob.glob(os.path.join(a.savedir, '*.sav')): lib._SAVCACHE[os.path.basename(f)[:-4]] = open(f, 'rb').read()
K = json.load(open(os.path.join(REPO, 'roms', 'jp_rev_a', 'experiments', 'sf2', 'sf2_keys.json')))
keys = [k for k, n in K['keys'] for _ in range(n)]
C = lib.Corpus('unlock_runs/f1_organic/corpus.jsonl'); g.set_organic(1); C.replay(197)
runs = []
for f, k in enumerate(keys):
    g.keys(k); g.run(1); key = (g.peek(0xDD69), g.peek(0xD863), '%02X:%02X' % lib.cur())
    if runs and runs[-1][2:] == list(key): runs[-1][1] += 1
    else: runs.append([f, 1] + list(key))
os.makedirs(os.path.dirname(a.report), exist_ok=True)
with open(a.report, 'w', newline='') as fo:
    w = csv.writer(fo, lineterminator='\n'); w.writerow(['first_frame', 'frames', 'song', 'wave', 'mode_state'])
    for r in runs: w.writerow([r[0], r[1], '%02X' % r[2], r[3], r[4]])
tot = {}
for r in runs: tot[(r[3], r[2])] = tot.get((r[3], r[2]), 0) + r[1]
for (wv, s), n in sorted(tot.items()): print('wave %d song %02X: %d frames' % (wv, s, n))
