#!/usr/bin/env python3
"""The pitches of sound $29 as BGB plays it (docs §16.20).

  tools/jp/totaka_pitch.py ROM.gb OUTDIR [--save SAVE]

Boots BGB with the fast calibration sanity check combo (every key but B). The test ends NG in BGB, asks for sound $29 and stops in an endless loop, so nothing
else sounds. BGB writes its output as WAV. The figure is played in unison in three octaves; the band 255-395 Hz holds one of them (C#4 to F#4), so its
strongest frequency is the note. Writes sound_29_pitch.csv: start (from the request), length, frequency, nearest
equal-tempered note, distance in cents."""
import argparse, csv, glob, os, shutil, sys, wave
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument('rom'); ap.add_argument('out')
ap.add_argument('--save'); ap.add_argument('--free', type=int, default=3600); a = ap.parse_args(); out = os.path.abspath(a.out); os.makedirs(out, exist_ok=True)
sav = a.save
if not sav:
    os.environ['GBCAM_ROM'] = os.path.abspath(a.rom); from link_host import new_camera
    sav = os.path.join(out, 'camera.sav'); new_camera(os.path.abspath(a.rom), sav, 0)
mine = os.path.join(out, 'bgbdir'); src = os.environ['BGB_DIR']
if not os.path.isdir(mine): shutil.copytree(src, mine)
os.environ['BGB_DIR'] = mine; import bgb_run; bgb_run.BGB = mine
log = os.path.join(mine, 'debugmsg.txt')
if os.path.exists(log): os.remove(log)
pre = 'Z:' + os.path.join(out, 'snd').replace('/', '\\')
for f in glob.glob(os.path.join(out, 'snd*.wav')): os.remove(f)
bgb_run.run(os.path.abspath(a.rom), os.path.abspath(sav), os.path.join(out, 'run'), [], combo=0xFD, free=a.free, tail=60, br=None,
            extra=['-setting', 'DebugMsgFile=1', '-wp', '0A:6B4E//x/NG %TOTALCLKS%,DD68//w/SND %a% %TOTALCLKS%', '-setting', 'WavFileOut=1', '-setting', 'RecordPrefix=' + pre])
fn = glob.glob(os.path.join(out, 'snd*.wav'))
w = wave.open(fn[0]); sr = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), '<i2').reshape(-1, w.getnchannels()).astype(float).mean(1)
# the request in the WAV, counted back from the last mailbox write (one per frame), as the WAV leaves out part of the boot; the counter advances 35,112 a frame
ck = lambda l: int(l.split()[-1], 16)
L = [l for l in open(log).read().splitlines() if l]; ng = next(ck(l) for l in L if l.startswith('NG')); t0 = len(x) / sr - (ck(L[-1]) - ng) / 35112 * 70224 / 4194304
N, H = 6144, 512; win = np.hanning(N); fr = np.fft.rfftfreq(8 * N, 1 / sr); band = (fr > 255) & (fr < 395); NAMES = 'C C# D D# E F F# G G# A A# B'.split(); seg = []
for i in range(int(t0 * sr), len(x) - N, H):
    y = x[i:i + N]; e = np.abs(np.diff(y)).mean(); sp = np.abs(np.fft.rfft((y - y.mean()) * win, 8 * N)); f = fr[band][sp[band].argmax()]
    loud = sp[band].max() > 0.05 * N; m = 69 + 12 * np.log2(f / 440); n = int(round(m)) if loud else None
    if seg and seg[-1][0] == n: seg[-1][2] = i + H; seg[-1][3].append((sp[band].max(), f))
    else: seg.append([n, i, i + H, [(sp[band].max(), f)]])
rows = []
for n, i, j, fs in seg:
    if n is None or (j - i) / sr < 0.08: continue
    f = max(fs)[1]; rows.append(['%.2f' % ((i + N / 2) / sr - t0), '%.2f' % ((j - i) / sr), '%.1f' % f, NAMES[n % 12] + str(n // 12 - 1), '%+.0f' % (100 * (69 + 12 * np.log2(f / 440) - n))])
with open(os.path.join(out, 'sound_29_pitch.csv'), 'w', newline='') as fh: c = csv.writer(fh, lineterminator='\n'); c.writerow(['start_s', 'length_s', 'frequency_Hz', 'note', 'cents']); c.writerows(rows)
for r in rows: print(*r)
