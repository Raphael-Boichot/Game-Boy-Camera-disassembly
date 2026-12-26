#!/usr/bin/env python3
"""The readable RAM tables: docs/ram_tables_retail.md, docs/ram_tables_hello_kitty.md, docs/ram_tables_debagame.md.

  python3 tools/ram_tables.py            write the three pages
  python3 tools/ram_tables.py --check    compare them with a fresh build (used by check_repo_consistency.py)

Sources, never edited here: the names and sizes roms/<rom>/disasm/ram_names_<tag>.csv, the save map roms/<rom>/sram/sram_map_<tag>.csv, the plain descriptions
roms/<rom>/disasm/ram_plain_<tag>.csv and the runs roms/<rom>/wram/ram_touch_<tag>.csv (tools/ram_touch.py). Keys of a plain description:
  wName        the variable of that name (the Hello Kitty page falls back on the Japanese text for a name the two ROMs share)
  D3F4-D3F7    one row for that range: the variables inside it are listed together
  +CF54-CF54   an extra row, for an object that has no name of its own in the source
  ~CF00-D17F   the same, for a temporary use of bytes that also have a main use
  S:01000      the row of the save map that starts there
The build stops when a row has no description, when a byte of the SRAM, WRAM or HRAM is in no row, when the three retail ROMs disagree, or when a run touched a
byte that no row names.
"""
import csv, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
FOLDER = {'jp': 'jp_rev_a', 'us': 'us_eu', 'gold': 'gold', 'kitty': 'hello_kitty', 'proto': 'prototype_debagame'}
PAGES = {'retail': ('ram_tables_retail.md', ['jp', 'us', 'gold']), 'kitty': ('ram_tables_hello_kitty.md', ['kitty']), 'proto': ('ram_tables_debagame.md', ['proto'])}

def rd(tag, sub, name):
    p = os.path.join(REPO, 'roms', FOLDER[tag], sub, '%s_%s.csv' % (name, tag))
    with open(p, newline='', encoding='utf-8') as f: return list(csv.DictReader(f))
def hx(s): return re.sub(r'\$([0-9A-Fa-f]+)', r'0x\1', s)
def h(a, n=4): return '0x%0*X' % (n, a)
def rg(a, b, n=4): return '`%s`' % h(a, n) if a == b else '`%s-%s`' % (h(a, n), h(b, n))
def num(n): return format(n, ',')
def die(m): sys.exit('ram_tables: ' + m)
def ranges(s):
    o = []
    for x in sorted(s):
        if o and o[-1][1] == x - 1: o[-1][1] = x
        else: o.append([x, x])
    return [tuple(x) for x in o]

# ---------------------------------------------------------------- the sections: (first address, title, sentence under the title)
WSEC = {
 'retail': [
  (0xD180, 'Copies to the screen and sprites', ''),
  (0xD500, 'Sprite animations, copy queue, random numbers, list of photos', ''),
  (0xD583, 'Camera settings and sensor registers', 'The registers are those of the sensor chip, seen by the program at `0xA000-0xA035`; see the [sensor guide](19_sensor_guide.md).'),
  (0xD5CE, 'Screen being shown and menu cursors', 'The mode and the state are the two bytes to watch in a debugger: they tell which screen is running ([the 34 modes](02_wram_hram_map.md#23-the-state-machine-0xd5ce-mode-0xd5cf-state-and-the-34-entry-mode-table)).'),
  (0xD600, 'Pen, stamps and COMPOSE', ''),
  (0xD643, 'Hot-spots and save dialogs', ''),
  (0xD673, 'Slide show and animation', ''),
  (0xD7C1, 'SHOOT options, self-timer, time-lapse, MONTAGE and PANORAMA', ''),
  (0xD800, 'Print screens', ''),
  (0xD815, 'Title, LINK menu and Space Fever II', ''),
  (0xD890, 'D.J.: the music editor and player', 'The song itself (`0xD93D-0xD9D1`) is the copy of the save range `0x01061-0x010B9`.'),
  (0xD9D7, 'BALL, character choice, link screen', ''),
  (0xDA16, 'Main menu, keyboard, RECORD screen', ''),
  (0xDA49, 'Copies of the save: owner, photo tag, counters', 'These bytes are loaded from the save and written back to it.'),
  (0xDAAC, 'Erase animation', ''),
  (0xDB4D, 'Printer', ''),
  (0xDC43, 'Link cable', ''),
  (0xDD00, 'Sound driver', ''),
  (0xDE00, 'Stack', '')],
 'kitty': [
  (0xD000, 'Sound driver', ''),
  (0xD080, 'Printing', ''),
  (0xD600, 'Sprites and copies to the screen', ''),
  (0xD800, 'Message text, screen registers, fades, random numbers', ''),
  (0xD8D6, 'Keys', ''),
  (0xD8E0, 'Prompts, messages, menus', ''),
  (0xD8FC, 'Camera screen, slide show, Strawberry Channel', ''),
  (0xD930, 'Album and print choice', ''),
  (0xD93F, 'Kitt host, fruit game, scratch card', ''),
  (0xD960, '15 puzzle', ''),
  (0xD97D, 'Name card editor and album comment', ''),
  (0xD993, 'Stamps', ''),
  (0xD9FB, 'Photo exchange', ''),
  (0xDA04, 'Camera settings and sensor registers', 'The registers are those of the sensor chip, seen by the program at `0xA000-0xA035`; see the [sensor guide](19_sensor_guide.md).'),
  (0xDA52, 'Copies of the save: photo tag, counters, owner', 'These bytes are loaded from the save and written back to it.'),
  (0xDAEE, 'Moving objects and background scripts', ''),
  (0xDCE1, 'Printer', ''),
  (0xDD42, 'Link cable', ''),
  (0xDD5E, 'Stack', '')],
 'proto': [
  (0xC000, 'Sprites', ''),
  (0xC0A0, 'Screens, menus and pictures', ''),
  (0xC0D4, 'Link cable test and save memory tests', ''),
  (0xC0E5, 'Settings, dithering and sensor registers', 'The registers are those of the sensor chip, seen by the program at `0xA000-0xA035`; see the [sensor guide](19_sensor_guide.md).'),
  (0xC169, 'Free memory', ''),
  (0xD000, 'Picture and stack', '')]}

def flags(tag):
    """address -> (read, written) in the runs, the three areas in one dictionary per area."""
    d = {'SRAM': {}, 'WRAM': {}, 'HRAM': {}}
    for r in rd(tag, 'wram', 'ram_touch'):
        for a in range(int(r['start'], 16), int(r['end'], 16) + 1): d[r['area']][a] = (r['read'] == '1', r['written'] == '1')
    return d

class Page:
    def __init__(s, page):
        s.page = page; s.file, s.tags = PAGES[page]; t = s.tag = s.tags[0]
        s.plain = {r['key']: r['plain'] for r in rd(t, 'disasm', 'ram_plain')}
        base = {} if page != 'kitty' else {r['key']: r['plain'] for r in rd('jp', 'disasm', 'ram_plain')}
        s.names = rd(t, 'disasm', 'ram_names'); s.sram = rd(t, 'sram', 'sram_map')
        for o in s.tags[1:]:
            if [(r['addr'], r['size'], r['name']) for r in rd(o, 'disasm', 'ram_names')] != [(r['addr'], r['size'], r['name']) for r in s.names]: die('the RAM names of %s and %s differ' % (t, o))
            if [(r['flat_start'], r['flat_end']) for r in rd(o, 'sram', 'sram_map')] != [(r['flat_start'], r['flat_end']) for r in s.sram]: die('the save maps of %s and %s differ' % (t, o))
        s.touch = [flags(o) for o in s.tags]
        used = set(); fold = [(int(k[:4], 16), int(k[5:9], 16), k) for k in s.plain if re.fullmatch(r'[0-9A-F]{4}-[0-9A-F]{4}', k)]
        s.rows = []; group = {}
        for r in s.names:
            a = int(r['addr'], 16); n = int(r['size']); txt = s.plain.get(r['name'], base.get(r['name'])); u = {'a': a, 'b': min(a + n - 1, 0xDFFF if a < 0xE000 else 0xFFFE), 'names': [r['name']], 'tag': r['tag'], 'scope': r['scope']}
            if r['name'] in s.plain: used.add(r['name'])
            if txt is None:
                k = next((k for x, y, k in fold if x <= a <= y), None)
                if k is None: die('%s: no description for %s' % (t, r['name']))
                used.add(k)
                if k in group: group[k]['names'].append(r['name']); group[k]['tag'] = 'I' if 'I' in (group[k]['tag'], r['tag']) else r['tag']; continue
                u.update(a=int(k[:4], 16), b=int(k[5:9], 16)); group[k] = u; txt = s.plain[k]
            u['txt'] = txt; s.rows.append(u)
        for k, v in s.plain.items():
            if k[0] in '+~': used.add(k); s.rows.append({'a': int(k[1:5], 16), 'b': int(k[6:10], 16), 'names': [], 'tag': 'C', 'scope': '*' if k[0] == '+' else 'shared', 'txt': v})
            elif k.startswith('S:'): used.add(k)
        if set(s.plain) - used: die('%s: descriptions of nothing: %s' % (t, ', '.join(sorted(set(s.plain) - used))))
        s.rows.sort(key=lambda r: (r['a'], -r['b'], r['names']))
        s.gaps(); s.blank_sram()

    def seen(s, area, a): return any(any(t[area].get(a, (0, 0))) for t in s.touch)
    def gaps(s):
        """The bytes in no row: never touched, or an error; then the rows of the unused variables."""
        cov = set()
        for r in s.rows: cov |= set(range(r['a'], r['b'] + 1))
        allb = set(range(0xC000, 0xE000)) | set(range(0xFF80, 0xFFFF)); free = allb - cov; area = lambda a: 'WRAM' if a < 0xE000 else 'HRAM'
        bad = [a for a in free if s.seen(area(a), a)]
        if bad: die('%s: touched in the runs and in no row: %s' % (s.tag, ' '.join('%X-%X' % x for x in ranges(bad))))
        dead = lambda r: (r['tag'] == 'U' and re.match('Not used', r['txt']) or re.match('Not (a )?variable', r['txt'])) and not any(s.seen(area(a), a) for a in range(r['a'], r['b'] + 1))
        never = set(free)
        for r in s.rows:
            if dead(r): r['dead'] = True; never |= set(range(r['a'], r['b'] + 1))
        for r in s.rows:
            if not r.get('dead'): never -= set(range(r['a'], r['b'] + 1))
        s.never = never
        for a, b in ranges(free): s.rows.append({'a': a, 'b': b, 'names': [], 'tag': '', 'scope': '*', 'txt': 'Never touched', 'dead': True})
        s.rows.sort(key=lambda r: (r['a'], -r['b'], r['names']))

    # ------------------------------------------------------------ save memory
    def blank_sram(s):
        s.srows = []
        for r in s.sram:
            k = 'S:' + r['flat_start']
            if k not in s.plain: die('%s: no description for the save range %s' % (s.tag, r['flat_start']))
            s.srows.append({'a': int(r['flat_start'], 16), 'b': int(r['flat_end'], 16), 'txt': hx(s.plain[k]), 'block': r['block'], 'tag': r['tag']})
        cov = set()
        for r in s.srows: cov |= set(range(r['a'], r['b'] + 1))
        s.sfree = set()
        if s.page != 'proto':
            for n in range(1, 31):                      # the slots repeat: what slot 1 holds up to $FB8, then the tail of each
                o = 0x1000 * (n + 1); s.sfree |= {a for a in range(o + 0xFB8, o + 0x1000) if a not in cov}
                cov |= set(range(o, o + 0x1000))
        if cov != set(range(0x20000)): die('%s: bytes of the save in no row: %s' % (s.tag, ranges(set(range(0x20000)) - cov)[:9]))
        NEVER = {'retail': [0x2FEA, 0x1FFC], 'kitty': [0x2FF6], 'proto': []}[s.page]
        for r in s.srows:
            if r['a'] in NEVER: s.sfree |= set(range(r['a'], r['b'] + 1))
        bad = [a for a in s.sfree if s.seen('SRAM', a)]
        if s.page == 'kitty': s.sformat = set(bad); bad = []
        if bad: die('%s: save bytes said to be never touched, touched in the runs: %s' % (s.tag, ' '.join('%05X-%05X' % x for x in ranges(bad))))

    # ------------------------------------------------------------ text
    def table(s, rows, L):
        L += ['| Address | Bytes | What it holds | Name in the source |', '|---|---:|---|---|']
        for r in rows:
            n = r['names']; nm = '-' if not n else '`%s`' % n[0] if len(n) == 1 else '%d names, `%s` ...' % (len(n), n[0])
            t = hx(r['txt']); mark = '' if r['tag'] != 'I' else ' (?)'
            L.append('| %s | %s | %s%s | %s |' % (rg(r['a'], r['b']), num(r['b'] - r['a'] + 1), '*%s*' % t if r.get('dead') else t, mark, nm))
        L.append('')
    def stable(s, rows, L):
        L += ['| Address in the save | Bytes | What it holds |', '|---|---:|---|']
        for r in rows: L.append('| %s | %s | %s |' % (rg(r['a'], r['b'], 5), num(r['b'] - r['a'] + 1), r['txt']))
        L.append('')

def anchor(t): return re.sub(r'[^\w\- ]', '', t.lower()).replace(' ', '-')
TITLE = {'retail': 'Memory tables of the Japanese, International and Gold cameras', 'kitty': 'Memory tables of the Hello Kitty camera', 'proto': 'Memory tables of DEBAGAME'}
INTRO = {
 'retail': 'Every byte of the save memory and of the work memory, by increasing address, in plain words. The three ROMs (Pocket Camera Rev A, Game Boy Camera, Game Boy Camera Gold) use the same addresses for everything, so one table serves for the three.',
 'kitty': 'Every byte of the save memory and of the work memory of the Hello Kitty Pocket Camera, by increasing address, in plain words. This ROM is a different program: only the photo slots, the state vector and the calibration keep the layout of the other cameras.',
 'proto': 'Every byte of the save memory and of the work memory of the prototype DEBAGAME, by increasing address, in plain words. This ROM is a test program for the cartridge: it has no album, no owner and no checksum.'}
SBLOCK = {   # the overview of the save: first address, last address, text, section
 'retail': [(0x00000, 0x00FFF, 'Last picture seen by the sensor'), (0x01000, 0x010D8, 'Animation, D.J. song, counters, scores, print intensity'), (0x010D9, 0x011B1, 'Echo of the range above'),
            (0x011B2, 0x011D6, 'State vector: which slot holds which photo'), (0x011D7, 0x011FB, 'Echo of the state vector'), (0x011FC, 0x01FFB, 'Game Face'), (0x01FFC, 0x01FFF, 'CoroCoro tag'), (0x02000, 0x1FFFF, 'The 30 photo slots, 4,096 bytes each')],
 'kitty': [(0x00000, 0x00FFF, 'Last picture seen by the sensor'), (0x01000, 0x01016, 'Counters, Kitts, scores: not protected by a checksum'), (0x01017, 0x011B1, 'Free'),
            (0x011B2, 0x011D6, 'State vector: which slot holds which photo'), (0x011D7, 0x011FB, 'Echo of the state vector'), (0x011FC, 0x0188B, 'The three photos of the name card'), (0x0188C, 0x01FFF, 'Free'), (0x02000, 0x1FFFF, 'The 30 photo slots, 4,096 bytes each')],
 'proto': [(0x00000, 0x00FFF, 'Last picture seen by the sensor'), (0x01000, 0x01FFF, 'Used by the memory tests only'), (0x02000, 0x1FFFF, 'The 30 picture slots, 4,096 bytes each')]}
SSEC = {     # title, first address, last address, text
 'retail': [('Sensor picture', 0, 0xFFF, ''), ('Animation, D.J. song, counters and scores', 0x1000, 0x11B1, ''), ('State vector', 0x11B2, 0x11FB, ''), ('Game Face and CoroCoro tag', 0x11FC, 0x1FFF, 'No checksum protects this range.')],
 'kitty': [('Sensor picture', 0, 0xFFF, ''), ('Counters, Kitts and scores', 0x1000, 0x11B1, ''), ('State vector', 0x11B2, 0x11FB, ''), ('Name card photos', 0x11FC, 0x1FFF, 'No checksum protects this range.')],
 'proto': [('The whole save memory', 0, 0x1FFFF, 'No checksum, no "Magic", no list of the slots in use.')]}
DIFF = {
 'kitty': ['`0x0100D-0x01011` ("unknown data" there): print intensity, background of the name card, record of the fruit game, puzzle drawings solved, name card made.',
           'The three photos of the name card end at `0x0188B`: 3 x 35 tiles of 16 bytes.',
           'The echo of the owner (slot 1) is 12 bytes longer than the original.'],
 'proto': ['The "data of unknown purpose" at the end of a slot (`0x02FE8-0x02FFF` for the first) is the stack of the program: a picture is saved as a block of 4,096 bytes that ends with it.']}
HIGH = 'The high RAM is the small fast memory of the processor.'

def build(page):
    s = Page(page); T = s.tag; F = FOLDER[T]; L = []; toc = []; n = [0, 0]
    def H2(t): n[0] += 1; n[1] = 0; x = '%d. %s' % (n[0], t); toc.append('* [%s](#%s)' % (x, anchor(x))); L.extend(['## ' + x, ''])
    def H3(t): n[1] += 1; x = '%d.%d %s' % (n[0], n[1], t); toc.append('  * [%s](#%s)' % (x, anchor(x))); L.extend(['### ' + x, ''])
    def P(*t): L.extend([' '.join(t), ''])
    def unread(r):
        rows = [x for o in s.tags for x in acc[o]]
        return not any(t['WRAM' if a < 0xE000 else 'HRAM'].get(a, (0, 0))[0] for t in s.touch for a in range(r['a'], r['b'] + 1)) and not any(r['a'] <= x[0] <= r['b'] and x[1] in 'RP' for x in rows) and (any(r['a'] <= x[0] <= r['b'] for x in rows) or any(t['WRAM' if a < 0xE000 else 'HRAM'].get(a, (0, 0))[1] for t in s.touch for a in range(r['a'], r['b'] + 1)))
    acc = {o: [(int(r['addr'], 16), r['kind']) for r in rd(o, 'wram', 'wram_access')] for o in s.tags}

    H2('Save memory (SRAM)')
    P('Addresses are those of the save file, `0x00000-0x1FFFF` (128 KB). The processor sees it 8 KB at a time at `0xA000-0xBFFF`: the bank is the address divided by `0x2000`.')
    H3('Overview'); L += ['| Address in the save | Bytes | Block |', '|---|---:|---|']
    for a, b, t in SBLOCK[page]: L.append('| **%s** | %s | %s |' % (rg(a, b, 5), num(b - a + 1), t))
    L.append('')
    for t, a, b, x in SSEC[page]:
        H3(t)
        if x: P(x)
        s.stable([r for r in s.srows if a <= r['a'] <= b], L)
    if page != 'proto':
        spec = lambda r: r['txt'].startswith('**Slot')
        H3('One photo slot'); P('The table gives the addresses of slot 1. The 30 slots have the same layout: add `0x01000` for each slot after the first.')
        s.stable([r for r in s.srows if 0x2000 <= r['a'] < 0x3000 and not spec(r)], L)
        H3('Owner, calibration and random seed'); P('These records sit at the end of three slots, after the photo data. The same bytes are unused in the other slots.')
        s.stable([r for r in s.srows if r['a'] >= 0x2000 and spec(r)], L)
    H3('Address of each slot'); P('Slot N starts at `(N + 1) x 0x01000`.' if page != 'proto' else 'The program numbers the pictures from 0. Picture N starts at `(N + 2) x 0x01000`.')
    L += ['| Slot | Address | Slot | Address | Slot | Address |', '|---:|---|---:|---|---:|---|']
    for i in range(10): L.append('| ' + ' | '.join('%d | %s' % (k + (page != 'proto'), rg(0x2000 + k * 0x1000, 0x2FFF + k * 0x1000, 5)) for k in (i, i + 10, i + 20)) + ' |')
    L.append('')

    H2('Work memory (WRAM)')
    P('`0xC000-0xDFFF`, 8 KB. It is cleared at power-on. "(?)" marks a description that is deduced from the code and not proven.')
    W = [r for r in s.rows if r['a'] < 0xE000]; secs = WSEC[page]; first = secs[0][0]
    H3('Overview'); L += ['| Address | Bytes | Subject |', '|---|---:|---|']
    if first > 0xC000: L.append('| `0xC000-%s` | %s | Work buffers, shared by all the screens |' % (h(first - 1), num(first - 0xC000)))
    for i, x in enumerate(secs):
        e = secs[i + 1][0] - 1 if i + 1 < len(secs) else 0xDFFF; L.append('| %s | %s | %s |' % (rg(x[0], e), num(e - x[0] + 1), x[1]))
    L.append('')
    if first > 0xC000:
        B = [r for r in W if r['a'] < first]; race = [r for r in B if r['scope'] == '09' and page == 'retail']; main = [r for r in B if r['scope'] == '*']; rest = [r for r in B if r not in race and r not in main]
        if page != 'retail': main, rest = B, []
        H3('Work buffers: the photo being worked on'); P('This range is reused by almost every screen. Its main use is the photo being worked on%s.' % (': a copy of one slot of the save, laid out as in the slot' if page == 'retail' else ''))
        s.table(main, L)
        if rest: H3('Work buffers: other temporary uses'); P('The same bytes, used by one screen at a time. The description starts with the screen when only one uses it.'); s.table(rest, L)
        if race: H3('Work buffers: RUN! RUN! RUN! and the credits'); P('The race and the credits put their variables at the start of the same range.'); s.table(race, L)
    for i, (a, t, x) in enumerate(secs):
        e = secs[i + 1][0] if i + 1 < len(secs) else 0xE000; H3(t)
        if x: P(x)
        s.table([r for r in W if a <= r['a'] < e], L)

    H2('High RAM (HRAM)'); P('`0xFF80-0xFFFE`, 127 bytes.', HIGH); s.table([r for r in s.rows if r['a'] >= 0xFF80], L)

    H2('Never touched')
    P('A byte is listed here when no instruction names it and when no run read it or wrote it. Clearing the memory at power-on does not count. The runs are key sequences played in the emulator core, with ordinary and damaged saves, prints and link exchanges.' if page != 'proto' else 'A byte is listed here when no instruction names it and when no run read it or wrote it. Clearing the memory at power-on does not count. The runs are key sequences played in the emulator core.')
    H3('In the save memory')
    if page == 'proto': P('None: the memory tests write every byte.')
    else:
        if page == 'kitty': s.sfree |= set(range(0x1017, 0x11B2)) | set(range(0x188C, 0x2000))
        P('%s bytes are free.%s `XX` goes from `03` to `1F`.' % (num(len(s.sfree)), '' if page == 'retail' else ' Only the complete format of the save, from the erase screen, writes most of them.'))
        L += ['| Address in the save | Bytes | Where |', '|---|---:|---|']
        lo = [x for x in ranges(s.sfree) if x[0] < 0x2000]; 
        if page == 'kitty': lo = [(0x1017, 0x11B1), (0x188C, 0x1FFF)]
        for a, b in lo: L.append('| %s | %s | %s |' % (rg(a, b, 5), num(b - a + 1), {0x1FFC: 'In front of the CoroCoro tag', 0x1017: 'After the counters', 0x188C: 'After the name card photos'}[a]))
        ends = {}
        for a, b in ranges(s.sfree):
            while a <= b:
                if a >= 0x2000: e = min(b, a | 0xFFF); ends.setdefault((a & 0xFFF, e & 0xFFF), []).append((a >> 12) - 1); a = e + 1
                else: a = b + 1
        for (x, y), sl in sorted(ends.items(), key=lambda k: k[1]):
            where = 'End of slot %s' % sl[0] if len(sl) == 1 else 'End of each other slot (%d slots)' % len(sl)
            a0 = (sl[0] + 1) << 12; L.append('| %s | %s | %s |' % (rg(a0 + x, a0 + y, 5) if len(sl) == 1 else '`0xXX%03X-0xXX%03X`' % (x, y), num(y - x + 1) if len(sl) == 1 else '%s each' % (y - x + 1), where))
        L.append('')
    for t, lo, hi in (('In the work memory', 0xC000, 0xDFFF), ('In the high RAM', 0xFF80, 0xFFFE)):
        H3(t); R = [x for x in ranges(s.never) if lo <= x[0] <= hi]; P('%s bytes in %d ranges.' % (num(sum(b - a + 1 for a, b in R)), len(R)))
        L += ['| Address | Bytes | Address | Bytes | Address | Bytes |', '|---|---:|---|---:|---|---:|']
        k = (len(R) + 2) // 3
        for i in range(k): L.append('| ' + ' | '.join('%s | %s' % (rg(*R[j]), num(R[j][1] - R[j][0] + 1)) if j < len(R) else ' | ' for j in (i, i + k, i + 2 * k)) + ' |')
        L.append('')
    if page == 'retail':
        low = min(a for t in s.touch for a in range(0xDE00, 0xE000) if any(t['WRAM'].get(a, (0, 0))))
        L[-1:] = ['', 'The stack has room down to `0xDE00`; the runs never went below `%s`.' % h(low), '']
    U = [r for r in s.rows if not r.get('dead') and unread(r)]
    H3('Written but never read'); P('The game writes these bytes, but no instruction reads them back.' if U else 'None.')
    if U: s.table(U, L)

    H2('To compare with other documents')
    inj = 'https://github.com/Raphael-Boichot/Inject-pictures-in-your-Game-Boy-Camera-saves'
    C = [('Save memory', '[Inject-pictures-in-your-Game-Boy-Camera-saves](%s), %s' % (inj, {'retail': 'chapter "save RAM format by increasing adresses": same addresses, same order', 'kitty': 'chapter "structure of the Hello Kitty Pocket Camera save"', 'proto': 'chapter "structure of the Debagame Tester"'}[page]))]
    if page == 'retail': C += [('Save memory: what differs from that map', '[docs, section 3.7](03_sram_map.md#37-differences-from-boichots-map)'), ('Save memory: evidence, checksums and repair rules', '[docs, section 3](03_sram_map.md)'), ('Work memory: evidence for each byte', '[docs, section 2](02_wram_hram_map.md)')]
    else: C.append(('Evidence, screens and checks of this ROM', '[README of the ROM](../roms/%s/README.md)' % F))
    if page != 'retail': C.append(('The other cameras', '[Memory tables of the Japanese, International and Gold cameras](ram_tables_retail.md)'))
    for o in s.tags:
        f = FOLDER[o]; who = {'jp': 'Japanese', 'us': 'International', 'gold': 'Gold'}.get(o); who = ' (%s)' % who if who else ''
        C.append(('Instructions that use each byte%s' % who, '[`wram_access_%s.csv`](../roms/%s/wram/wram_access_%s.csv), [`sram_access_%s.csv`](../roms/%s/sram/sram_access_%s.csv)' % (o, f, o, o, f, o)))
        C.append(('Bytes touched by the runs%s' % who, '[`ram_touch_%s.csv`](../roms/%s/wram/ram_touch_%s.csv)' % (o, f, o)))
    if page == 'retail': C.append(('Checksums and echoes', '[docs, section 23](23_sram_checksums.md)'))
    L += ['| Subject | Where |', '|---|---|'] + ['| %s | %s |' % c for c in C] + ['']
    if page in DIFF: P('What this table adds to the chapter of the Inject-pictures repository:'); L.extend(['* ' + x for x in DIFF[page]] + [''])
    head = ['# ' + TITLE[page], '', INTRO[page], '', 'Generated by `tools/ram_tables.py` from the tables of the repository. Other ROMs: ' + ', '.join('[%s](%s)' % (TITLE[p].replace('Memory tables of ', '').replace('the ', '', 1), PAGES[p][0]) for p in PAGES if p != page) + '.', '', '**Contents**', ''] + toc + ['']
    return '\n'.join(head + L).rstrip('\n') + '\n', s

if __name__ == '__main__':
    bad = 0; only = [x for x in sys.argv[1:] if x in PAGES]
    for p, (f, _) in PAGES.items():
        if only and p not in only: continue
        txt, s = build(p); path = os.path.join(REPO, 'docs', f)
        if '--check' in sys.argv:
            ok = os.path.exists(path) and open(path, encoding='utf-8').read() == txt; bad += not ok; print('ram_tables: docs/%s %s' % (f, 'up to date' if ok else 'is stale (run tools/ram_tables.py)'))
        else:
            open(path, 'w', encoding='utf-8', newline='\n').write(txt); print('ram_tables: docs/%s, %d WRAM / HRAM rows, %d save rows, never touched: %d save, %d WRAM / HRAM' % (f, len(s.rows), len(s.srows), len(s.sfree), len(s.never)))
    sys.exit(1 if bad else 0)
