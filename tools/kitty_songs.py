#!/usr/bin/env python3
"""Hello Kitty: every song of the sound bank decoded, compared with the songs of the Japanese ROM, and the songs that no id reaches.

  tools/kitty_songs.py KITTY.gb JP.gb [--check]            writes roms/hello_kitty/assets/songs_kitty.csv
  tools/kitty_songs.py KITTY.gb JP.gb --bgb OUTDIR         plays the unlisted songs in BGB (forced) and writes one WAV each
  (roms/hello_kitty/assets/unlisted_songs/ holds them as MP3: ffmpeg -i NAME.wav -c:a libmp3lame -b:a 128k NAME.mp3)

The two ROMs have the same music engine (docs §16.20): a table of words, one 11-byte header per song {transposition, duration table,
four track lists}, a track list of pattern pointers ended by $00xx (stop) or $FFxx + address (loop), and patterns made of lengths
($A0-$AF), notes, rests ($01) and the commands $9B-$9F. Kitty: table 0F:572F, ids 1-$2F (Snd_RequestSong ignores an id of $30 or more).
Japanese ROM: table 1F:57C6, ids 1-$48.

Comparison, per Kitty song: `same` = the decoded tracks are equal to those of a Japanese song (patterns, lengths in frames, instruments,
wave shapes, loop points; the addresses are left out, because the data sit elsewhere). Otherwise two measures against every Japanese
song: `best_match` = the share of (pitch, length) pairs in common, in order (difflib ratio, all tracks), and `interval_run` = the longest
run of equal intervals between two tone tracks, whatever the key and the tempo. `edited` needs a share of at least 0.5 or a run of
16 intervals; everything else is `new`.

Unlisted songs: a header is searched at every address of the song area (duration table inside the block of tables 0F:416C-41C8, track
lists close behind the header) and kept when no table entry points to it and its bytes are read by no listed song.
"""
import argparse, collections, csv, difflib, io, os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE); KD = os.path.join(REPO, 'roms', 'hello_kitty')
OUT = os.path.join(KD, 'assets', 'songs_kitty.csv')
KBANK, KTAB, KN = 0x0F, 0x572F, 0x2F
JBANK, JTAB, JN = 0x1F, 0x57C6, 0x48
AREA = (0x572F, 0x7EE0)                                  # the song table and the song data of bank $0F (zeros after it)
DURTABS = (0x416C, 0x41C9)
EDITED_SHARE, EDITED_RUN = 0.5, 16
Track = collections.namedtuple('Track', 'patterns notes end')
Song = collections.namedtuple('Song', 'header transposition durations tracks used')

def decode(rom, bank, h):
    base = bank * 0x4000 - 0x4000
    def b(a): return rom[base + a]
    def w(a): return b(a) | b(a + 1) << 8
    def s8(v): return v - 256 if v > 127 else v
    used = set(range(h, h + 11)); tr0 = s8(b(h)); dt = w(h + 1); durs = tuple(b(dt + k) for k in range(16)); tracks = []
    for t in range(4):
        q = w(h + 3 + 2 * t)
        if not q: tracks.append(None); continue
        places, pats = [], []
        while True:
            places.append(q); x = w(q); used.update((q, q + 1))
            if x >> 8 == 0: end = 'stop'; break
            if x >> 8 == 0xFF:
                tg = w(q + 2); used.update((q + 2, q + 3))
                if tg not in places: q = tg; continue    # a jump into another list: it goes on there
                end = 'loop to %d' % places.index(tg); break
            pats.append(x); q += 2
            if len(pats) > 400: raise ValueError('track list without an end at %04X' % q)
        d, tr, length, notes, raw = durs, tr0, 0, [], []
        for x in pats:
            ops, j, loop = [], x, None
            while True:
                c = b(j)
                if c == 0: used.add(j); break
                n = {0x9D: 4, 0x9E: 3, 0x9F: 2, 0x9B: 2}.get(c, 1); arg = [b(j + 1 + k) for k in range(n - 1)]; used.update(range(j, j + n))
                if c == 0x9D and t == 2:                  # track 3: the first two operands are the address of a 16-byte wave
                    a = arg[0] | arg[1] << 8; ops.append(('wave', tuple(b(a + k) for k in range(16)), arg[2]))
                elif c == 0x9D: ops.append(('instrument',) + tuple(arg))
                elif c == 0x9E: a = arg[0] | arg[1] << 8; d = tuple(b(a + k) for k in range(16)); ops.append(('durations', d))
                elif c == 0x9F: tr = s8(arg[0]); ops.append(('transposition', tr))
                elif c == 0x9B: ops.append(('repeat', arg[0])); loop = (len(notes), arg[0])
                elif c == 0x9C:
                    ops.append(('again',))
                    if loop: notes += notes[loop[0]:] * ((loop[1] & 0x7F) - 1); loop = None
                elif c & 0xF0 == 0xA0: length = d[c & 15]; ops.append(('length', length))
                else: ops.append(('note', c)); notes.append((c if t == 3 or c == 1 else c + tr, length))
                j += n
                if len(ops) > 3000: raise ValueError('pattern without an end at %04X' % x)
            raw.append(tuple(ops))
        tracks.append(Track(tuple(raw), tuple(notes), end))
    return Song(h, tr0, durs, tuple(tracks), used)

def table(rom, bank, tab, n):
    o = bank * 0x4000 - 0x4000 + tab
    return {i + 1: decode(rom, bank, rom[o + 2 * i] | rom[o + 2 * i + 1] << 8) for i in range(n)}
def content(s): return (s.transposition, s.durations, tuple(t and (t.patterns, t.end) for t in s.tracks))
def flat(s): return [x for t in s.tracks if t for x in t.notes]
def intervals(t):
    n = [c for c, _ in t.notes if c != 1]
    return [y - x for x, y in zip(n, n[1:])]
def run_length(a, b):
    best = 0
    for x in a.tracks[:3]:
        for y in b.tracks[:3]:
            if x and y:
                p, q = intervals(x), intervals(y)
                if any(p) and any(q):
                    m = difflib.SequenceMatcher(None, p, q, False).find_longest_match(0, len(p), 0, len(q))
                    if len(set(p[m.a:m.a + m.size])) > 2: best = max(best, m.size)     # a repeated note or a trill is no melody
    return best
def frames(s): return max(sum(n for _, n in t.notes) for t in s.tracks if t)

def unlisted(rom, songs):
    base = KBANK * 0x4000 - 0x4000; used = set().union(*(s.used for s in songs.values())); out = []
    for h in range(AREA[0], AREA[1] - 11):
        if h in used: continue
        dt, *ls = struct.unpack('<5H', rom[base + h + 1:base + h + 11])
        if not DURTABS[0] <= dt < DURTABS[1] or not any(ls) or not all(x == 0 or h + 11 <= x < h + 0x40 for x in ls): continue
        try: out.append(decode(rom, KBANK, h))
        except (ValueError, IndexError): continue
    return out

def rows(K, J):
    ks, js = table(K, KBANK, KTAB, KN), table(J, JBANK, JTAB, JN); extra = unlisted(K, ks)
    names = {r['id']: r['name'] for r in csv.DictReader(open(os.path.join(KD, 'disasm', 'sound_names_kitty.csv'), encoding='utf-8')) if r['channel'] == 'music'}
    seen, out = {}, []
    for i, s in list(ks.items()) + [(None, s) for s in extra]:
        c = content(s); f = flat(s); same = [j for j, t in js.items() if content(t) == c]
        share, sj = max(((difflib.SequenceMatcher(None, f, flat(t), False).ratio(), -j) for j, t in js.items()))
        run, rj = max((run_length(s, t), -j) for j, t in js.items())
        v = 'same' if same else 'edited' if share >= EDITED_SHARE or run >= EDITED_RUN else 'new'
        out.append(['%02X' % i if i else '-', '0F:%04X' % s.header, names.get('%02X' % i, '') if i else 'unlisted (no table entry)', sum(1 for t in s.tracks if t), len(f), frames(s),
                    '; '.join(t.end for t in s.tracks if t), '%02X' % seen[s.header] if s.header in seen else '', v, ' '.join('%02X' % j for j in same),
                    '%.2f (%02X)' % (share, -sj), '%d (%02X)' % (run, -rj) if run else '0'])
        if i: seen.setdefault(s.header, i)
    return out, ks, extra
HEAD = ['id', 'header', 'name', 'tracks', 'notes', 'frames', 'ends', 'same_data_as', 'verdict', 'same_as_jp', 'best_match_jp', 'interval_run_jp']

def bgb(K, extra, outdir, rompath):
    """Forced: a ROM copy whose table entry of song 3 (the main menu) points to the unlisted header; the menu is opened and left alone."""
    sys.path.insert(0, os.path.join(HERE, 'jp')); import bgb_run, glob, shutil, wave
    os.makedirs(outdir, exist_ok=True); outdir = os.path.abspath(outdir)
    for s in extra:
        d = bytearray(K); o = KBANK * 0x4000 - 0x4000 + KTAB + 2 * 2; d[o:o + 2] = struct.pack('<H', s.header)
        name = 'unlisted_song_0F_%04X' % s.header; rom = os.path.join(outdir, name + '.gb'); open(rom, 'wb').write(d)
        sav = os.path.join(outdir, name + '_zero.sav'); open(sav, 'wb').write(bytes(0x20000)); pre = os.path.join(outdir, name + '_rec')
        n = 2 * frames(s) + 60
        os.environ['BGB_WP'] = '0F:%04X//r/HEADER %%TOTALCLKS%%,D069//w/SONG %%A%% %%TOTALCLKS%%' % s.header
        r = bgb_run.run(rom, sav, os.path.join(outdir, name), [('A', 8, n)], free=700, tail=0, extra=['-setting', 'WavFileOut=1', '-setting', 'RecordPrefix=' + pre])
        log = open(os.path.join(bgb_run.BGB, 'debugmsg.txt'), errors='replace').read(); w = sorted(glob.glob(pre + '*.wav'))
        with wave.open(w[-1]) as f:                       # the end of the recording is the end of the run: keep the last 2 loops
            ch, sw, sr = f.getnchannels(), f.getsampwidth(), f.getframerate(); x = f.readframes(f.getnframes())
        keep = int(2 * frames(s) / 59.7275 * sr) * ch * sw
        with wave.open(os.path.join(outdir, name + '.wav'), 'wb') as f: f.setnchannels(ch); f.setsampwidth(sw); f.setframerate(sr); f.writeframes(x[-keep:])
        print(name, 'header read in BGB:', log.count('HEADER'), 'times; %.1f s kept' % (2 * frames(s) / 59.7275))
        for p in w + [rom, sav]: os.remove(p)

if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('kitty'); ap.add_argument('jp'); ap.add_argument('--check', action='store_true'); ap.add_argument('--bgb'); a = ap.parse_args()
    K, J = open(a.kitty, 'rb').read(), open(a.jp, 'rb').read(); rs, ks, extra = rows(K, J)
    if a.bgb: bgb(K, extra, a.bgb, a.kitty); sys.exit()
    f = io.StringIO(); w = csv.writer(f, lineterminator='\n'); w.writerow(HEAD); w.writerows(rs)
    c = collections.Counter(r[8] for r in rs if r[0] != '-')
    print('songs: %d ids, %d different; %s; %d unlisted' % (len(ks), len({s.header for s in ks.values()}), ', '.join('%s %d' % x for x in sorted(c.items())), len(extra)))
    if a.check:
        if open(OUT, encoding='utf-8').read() != f.getvalue(): sys.exit('songs_kitty.csv is stale: rerun tools/kitty_songs.py')
    else: open(OUT, 'w', encoding='utf-8', newline='').write(f.getvalue())
