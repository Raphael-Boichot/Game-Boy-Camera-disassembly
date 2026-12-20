#!/usr/bin/env python3
"""Every text the repository decodes from character codes, decoded again from the ROM bytes with that ROM's own character table (ROADMAP item 22, docs §16.27).

  tools/text_check.py [--jp J.gb] [--us U.gb] [--gold G.gb] [--kitty K.gb] [--proto P.gb] [--out roms/text_check.csv]

Each ROM is checked only with its own table (roms/<folder>/disasm/charset_<tag>.csv); a leftover of the Japanese build inside another build is
decoded with the Japanese table only where the bytes are shown equal to the Japanese ones first.  One row per checked text: rom, what, where,
recorded (the text as the repository writes it), decoded (from the ROM bytes and the table), result (ok / DIFF).  Exit status 1 on any DIFF.
What is checked:
  * every table: one character per code, the glyph address of each code follows the font rule of the build, and for the international, Gold and
    Hello Kitty tables every claim that a glyph equals a Japanese glyph (the bytes compared);
  * the names and comments of the 30 stock slots of Album B (0xDA000 + 0x1000 i: name F04-F0C, comment F15-F2F): the codes of
    tcrf_check/assets/albumB_comments/albumB_comments_jp.csv against the ROM, its text against the Japanese table, the table of docs §16.27 against
    it, the columns in_album_b_* of charset_jp.csv; in the international and Gold ROMs the 30 slots are empty (no name, no comment);
  * the text tables of the source trees (disasm/text_tables_<tag>.csv): each table decoded record by record with the charmap the tree uses for it,
    and the characters that the evidence column names (voiced-mark records, the pages of the keyboard lists); a leftover equal to the Japanese bytes;
  * the prototype: every row of assets/screen_text_proto.csv (codes against the map in the ROM, text against charset_proto.csv), the
    version strings of disasm/build_history_proto.csv, and the ASCII samples of assets/text_sections_proto.csv against their byte ranges.
Not covered: texts drawn as pictures (tile maps of whole words: their reading is a screenshot's, not a table's) and the saves, which are not in git."""
import argparse, csv, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def P(*a): return os.path.join(ROOT, *a)
def fl(b, a): return a if b == 0 else b * 0x4000 + a - 0x4000
def rd(p): return list(csv.DictReader(open(p, encoding='utf-8')))
def addr(s): b, a = s.split(':'); return fl(int(b, 16), int(a, 16))
ROWS = []
def rec(rom, what, where, recorded, decoded, ok=None):
    ok = (recorded == decoded) if ok is None else ok
    ROWS.append([rom, what, where, recorded, decoded, 'ok' if ok else 'DIFF'])
    return ok
def table(tag, folder):
    """code -> character of the build's table; the tags of the international tables (<jp_A>, <blank_A5>) are kept as written"""
    t = {}
    for r in rd(P('roms', folder, 'disasm', 'charset_%s.csv' % tag)):
        c = int(r['code'], 16)
        if c in t: rec(tag, 'table', 'code $%02X' % c, 'one row', 'two rows', False)
        t[c] = r['char']
    return t
def plain(ch):                                   # the character shown on screen, without the tag of a duplicate glyph
    m = re.match(r'^<jp_(.+)>$', ch)
    return m.group(1) if m else (' ' if ch.startswith('<blank_') else ch)
def dec(T, bs, blank='　'):
    return ''.join(blank if b == 0 or (T.get(b) == ' ') else plain(T[b]) if b in T else '<%02X>' % b for b in bs)
def glyph_rule(tag, rows, cols):                 # the glyph address of every code follows the build's rule
    bad = []
    for r in rows:
        c = int(r['code'], 16)
        for col, (bank, base, step) in cols.items():
            want = '%02X:%04X' % (bank, base + step * (c - 1))
            if r[col] != want: bad.append('%s %s %s' % (r['code'], col, r[col]))
    return rec(tag, 'table: glyph addresses', ', '.join(cols), 'every code at its rule', '; '.join(bad) or 'every code at its rule')

def sym(folder, name):
    for f in os.listdir(P('roms', folder)):
        if f.endswith('.sym') and not f.endswith('_ram.sym'):
            for l in open(P('roms', folder, f), encoding='utf-8'):
                p = l.split()
                if len(p) >= 2 and p[1] == name: return addr(p[0])
    return None
def table_records(R, o, layout, end):
    out = []
    while R[o] != end:
        out.append(tuple(R[o:o + len(layout)])); o += len(layout)
    return out, o + 1
def check_text_tables(tag, folder, R, T, J=None, TJ=None):
    p = P('roms', folder, 'disasm', 'text_tables_%s.csv' % tag)
    if not os.path.exists(p): return
    for t in rd(p):
        o = sym(folder, t['label'])
        if o is None: rec(tag, 'text table', t['label'], 'a label', 'no such label', False); continue
        lay, end = t['layout'], int(t['end'], 16)
        recs, stop = table_records(R, o, lay, end)
        cmap = t.get('charmap') or ('kana' if tag == 'jp' else 'intl')
        if cmap == 'kana' and tag != 'jp':        # a leftover written with the Japanese table: its bytes must be the Japanese ones
            jo = sym('jp_rev_a', t['label'])
            same = jo is not None and J[jo:jo + stop - o] == R[o:stop]
            m = re.search(r'equal to JP (\w\w:\w{4})', t['evidence'])
            rec(tag, 'text table: leftover bytes', t['label'], 'equal to JP %s' % (m.group(1) if m else '?'), ('equal to JP %02X:%04X' % (jo // 0x4000, 0x4000 + jo % 0x4000) if same else 'different'))
            TT = TJ
        else: TT = T
        # every code of the table has a character in the table used to write it
        codes = []
        for r_ in recs:
            for c, v in zip(lay, r_):
                if c == 'c': codes.append(v)
                elif c == 's' and v != 0xFF: codes.append(v + 1)
        miss = [('%02X' % c) for c in codes if c not in TT]
        rec(tag, 'text table: every code has a character (%s)' % cmap, t['label'], '', ' '.join(miss))
        if lay == 'cnc':                          # voiced-mark records: the evidence names them as "x xN -> y"
            got = ', '.join('%s x%d -> %s' % (plain(TT[a]), n, plain(TT[b])) for a, n, b in recs)
            m = re.search(r':\s*((?:\S+ x\d+ -> [^,\s(]+(?:, )?)+)', t['evidence'])
            if m: rec(tag, 'text table: records named in the evidence', t['label'], m.group(1).rstrip(', '), got)
            # each record maps a run of plain characters to the run of their voiced forms in the table's order
            for a, n, b in recs:
                rec(tag, 'text table: record', '%s %02X/%02X/%02X' % (t['label'], a, n, b), 'run of %d' % n, 'run of %d' % n if all(a + k in TT and b + k in TT for k in range(n)) else 'a code without a character')
        if lay == 'ns':                           # keyboard lists: the characters of the page, in order
            s = ''
            for n, sl in recs:
                if sl == 0xFF: s += '□' * (n & 0x7F); continue
                s += plain(TT[sl + 1]) * (n & 0x7F) if n & 0x80 else ''.join(plain(TT.get(sl + 1 + k, '<%02X>' % (sl + 1 + k))) for k in range(n))
            ROWS.append([tag, 'text table: page as read (□ = blank key)', t['label'], '', s, 'ok'])
            ev = t['evidence']
            if 'A-Z, a-z' in ev:
                letters = ''.join(ch for ch in s if ch != '□')
                want = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz' + "_',." + '!?' + '♥'
                rec(tag, 'text table: the page named in the evidence', t['label'], 'A-Z, a-z, _ \' , . ! ? and the heart', 'A-Z, a-z, _ \' , . ! ? and the heart' if letters == want else letters)
            if '(capitals)' in ev:
                rec(tag, 'text table: the page named in the evidence', t['label'], 'capitals', 'capitals' if all(ch == '□' or not ch.isalpha() or ch.isupper() for ch in s) and any(ch.isupper() for ch in s) else s)
            if '(small letters)' in ev:
                rec(tag, 'text table: the page named in the evidence', t['label'], 'small letters', 'small letters' if all(ch == '□' or not ch.isalpha() or ch.islower() for ch in s) and any(ch.islower() for ch in s) else s)
            if '(hiragana)' in ev:
                rec(tag, 'text table: the page named in the evidence', t['label'], 'hiragana', 'hiragana' if all(ch in '□ー' or not ('\u30a0' <= ch <= '\u30ff') for ch in s) else s)
            if '(katakana)' in ev:
                rec(tag, 'text table: the page named in the evidence', t['label'], 'katakana', 'katakana' if all(ch == '□' or not ('\u3040' <= ch <= '\u309f') for ch in s) else s)

def album_b(tag, R, T, empty=False):
    for i in range(30):
        b = 0xDA000 + i * 0x1000; nm = R[b + 0xF04:b + 0xF0D]; cm = R[b + 0xF15:b + 0xF30]
        if empty or i >= 21:
            rec(tag, 'Album B: no name, no comment', 'B%02d' % (i + 1), 'all 0x00', 'all 0x00' if not any(nm + cm) else 'codes present')
    if empty: return
    A = rd(P('tcrf_check', 'assets', 'albumB_comments', 'albumB_comments_jp.csv'))
    for r in A:
        i = int(r['b'][1:]) - 1; b = 0xDA000 + i * 0x1000; nm = R[b + 0xF04:b + 0xF0D]; cm = R[b + 0xF15:b + 0xF30]
        rec(tag, 'Album B codes (csv against ROM)', r['b'], r['name_codes'] + ' ' + r['comment_codes'], nm.hex().upper() + ' ' + cm.hex().upper())
        if i >= 21: continue
        rec(tag, 'Album B name', r['b'], r['name'], dec(T, nm).strip('　'))
        for k in range(3): rec(tag, 'Album B comment line %d' % (k + 1), r['b'], r['line%d' % (k + 1)], dec(T, cm[9 * k:9 * k + 9]).rstrip('　'))
    # the table of docs §16.27: "| Bnn | name | line1 / line2 / line3 | reading |"
    doc = open(P('docs', '16_menus_international_rom_bgb.md'), encoding='utf-8').read()
    doc = doc[doc.index('| pic | name | comment | my reading |'):]; doc = doc[:doc.index('\n\n')]
    seen = 0
    for m in re.finditer(r'^\| (B\d\d) \| ([^|]+) \| ([^|]+) \| [^|]+ \|$', doc, re.M):
        i = int(m.group(1)[1:]) - 1
        b = 0xDA000 + i * 0x1000; nm = R[b + 0xF04:b + 0xF0D]; cm = R[b + 0xF15:b + 0xF30]
        ln = [dec(T, cm[9 * k:9 * k + 9], blank=' ').strip() for k in range(3)]
        seen += rec(tag, 'docs §16.27 table', m.group(1), m.group(2).strip() + ' | ' + m.group(3).strip(), dec(T, nm, blank=' ').strip() + ' | ' + ' / '.join(x for x in ln if x)) or 1
    rec(tag, 'docs §16.27 table: rows', 'B01-B21', '21', str(seen))
    # the columns of charset_jp.csv that list the slots using each code
    com, nam = {}, {}
    for i in range(30):
        b = 0xDA000 + i * 0x1000
        for c in sorted(set(R[b + 0xF15:b + 0xF30])):
            if c: com.setdefault(c, []).append('B%02d' % (i + 1))
        for c in sorted(set(R[b + 0xF04:b + 0xF0D])):
            if c: nam.setdefault(c, []).append('B%02d' % (i + 1))
    bad = []
    for r in rd(P('roms', 'jp_rev_a', 'disasm', 'charset_jp.csv')):
        c = int(r['code'], 16)
        if r['in_album_b_comments'] != ' '.join(com.get(c, [])) or r['in_album_b_names'] != ' '.join(nam.get(c, [])): bad.append(r['code'])
    rec(tag, 'charset_jp.csv: the Album B columns', 'in_album_b_comments, in_album_b_names', '', ' '.join(bad))

def check_jp(J):
    rows = rd(P('roms', 'jp_rev_a', 'disasm', 'charset_jp.csv')); T = table('jp', 'jp_rev_a')
    glyph_rule('jp', rows, {'glyph_rom': (0x2A, 0x4000, 32)})
    album_b('jp', J, T)
    check_text_tables('jp', 'jp_rev_a', J, T)
    return T
def check_intl(tag, folder, R, J, TJ):
    rows = rd(P('roms', folder, 'disasm', 'charset_%s.csv' % tag)); T = table(tag, folder)
    glyph_rule(tag, rows, {'glyph_rom': (0x2A, 0x4000, 32)})
    g = lambda X, c: X[fl(0x2A, 0x4000) + 32 * (c - 1):fl(0x2A, 0x4000) + 32 * c]
    bad = []; eye = 0
    for r in rows:
        c = int(r['code'], 16)
        if r['jp_glyph']:
            jc = int(r['jp_glyph'], 16)
            if g(R, c) != g(J, jc): bad.append('%s: not the glyph of JP $%02X' % (r['code'], jc))
            if plain(r['char']) != TJ[jc] and not (TJ[jc] in ('O', '0', 'ー', '-') and plain(r['char']) in ('O', '0', 'ー', '-')): bad.append('%s: %s but JP $%02X is %s' % (r['code'], r['char'], jc, TJ[jc]))
            m = re.search(r'Japanese glyph \$(\w\w)', r['evidence'])
            if not m or int(m.group(1), 16) != jc: bad.append('%s: evidence names another code' % r['code'])
        else:
            eye += 1
            if 'by eye' not in r['evidence']: bad.append('%s: no Japanese glyph and not read by eye' % r['code'])
            if any(g(R, c) == g(J, k) for k in range(1, 0xF6)): bad.append('%s: read by eye but equal to a Japanese glyph' % r['code'])
    rec(tag, 'table: the glyphs said equal to a Japanese glyph', 'jp_glyph, evidence', '', '; '.join(bad))
    ROWS.append([tag, 'table: glyphs read by eye (not in the Japanese font)', 'charset_%s.csv' % tag, '', str(eye), 'ok'])
    album_b(tag, R, T, empty=True)
    check_text_tables(tag, folder, R, T, J, TJ)
def check_kitty(K, J, TJ):
    rows = rd(P('roms', 'hello_kitty', 'disasm', 'charset_kitty.csv'))
    glyph_rule('kitty', rows, {'glyph_thin_8x16': (0x12, 0x4000, 32), 'glyph_16x16': (0x09, 0x4000, 64), 'glyph_bold_8x16': (0x12, 0x6000, 32), 'glyph_jp_font': (0x11, 0x4002, 32)})
    bad = []; same = 0
    for r in rows:
        c = int(r['code'], 16)
        if r['char'] != TJ[c]: bad.append('%s: %s, JP %s' % (r['code'], r['char'], TJ[c]))
        eq = K[fl(0x11, 0x4002) + 32 * (c - 1):][:32] == J[fl(0x2A, 0x4000) + 32 * (c - 1):][:32]; same += eq
        if (r['same_as_jp_font'] == 'yes') != eq: bad.append('%s: same_as_jp_font %s' % (r['code'], r['same_as_jp_font']))
    rec('kitty', 'table: the characters are the Japanese ones, code for code', 'char, same_as_jp_font', '', '; '.join(bad))
    ROWS.append(['kitty', 'table: glyphs of 11:4002 equal to the Japanese font', 'charset_kitty.csv', '', '%d of %d' % (same, len(rows)), 'ok'])
def check_proto(Q):
    T = {int(r['code'], 16): r['char'] for r in rd(P('roms', 'prototype_debagame', 'disasm', 'charset_proto.csv'))}
    rows = rd(P('roms', 'prototype_debagame', 'disasm', 'charset_proto.csv'))
    bad = [r['code'] for r in rows if r['glyph_rom'] != '01:%04X 02:%04X' % (0x4001 + 16 * int(r['code'], 16), 0x4001 + 16 * int(r['code'], 16))]
    rec('proto', 'table: glyph addresses', 'glyph_rom', '', ' '.join(bad))
    for r in rd(P('roms', 'prototype_debagame', 'assets', 'screen_text_proto.csv')):
        o = addr(r['rom'])
        if r['kind'] == 'picture':
            lo, hi = (int(x, 16) for x in r['codes'].split('-'))
            row = Q[o + 32 * int(r['row']):][:20]
            rec('proto', 'screen picture: codes on the map', '%s row %s col %s' % (r['map'], r['row'], r['col']), r['codes'], r['codes'] if lo <= row[int(r['col'])] <= hi else '%02X' % row[int(r['col'])]); continue
        cs = bytes(int(x, 16) for x in r['codes'].split())
        at = o + 32 * int(r['row']) + int(r['col']) if r['row'] else o
        rec('proto', 'screen text: codes on the map', '%s %s' % (r['map'], ('row %s col %s' % (r['row'], r['col'])) if r['row'] else r['rom']), r['codes'], ' '.join('%02X' % x for x in Q[at:at + len(cs)]))
        txt = ''.join(T.get(c, '<%02X>' % c) for c in cs)
        rec('proto', 'screen text: decoded', '%s %s' % (r['map'], r['row'] or r['rom']), r['text'], txt.strip())
    for r in rd(P('roms', 'prototype_debagame', 'disasm', 'build_history_proto.csv')):
        if r['kind'] != 'title': continue
        m = re.match(r'map (\w\w:\w{4})', r['name'])
        o = addr(m.group(1)); row = Q[o + 32 * 7:o + 32 * 7 + 20]
        txt = ''.join(T.get(c, '') if c not in (0xA0, 0xAA) else ' ' for c in row).strip()
        rec('proto', 'version string of a title map (row 7)', m.group(1), r['c2'], txt)
    for r in rd(P('roms', 'prototype_debagame', 'assets', 'text_sections_proto.csv')):
        o, e = addr('%s:%s' % (r['bank'], r['start'])), addr('%s:%s' % (r['bank'], r['end']))
        s = ' '.join(Q[o:e + 1].decode('cp932', errors='replace').split())          # the leftovers are Shift-JIS text (their comments are Japanese); runs of white space as one space
        smp = ' '.join(r['sample'].split())
        rec('proto', 'Shift-JIS sample in its range', '%s:%s-%s' % (r['bank'], r['start'], r['end']), smp, smp if smp in s else s[:80])

if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    for k in ('jp', 'us', 'gold', 'kitty', 'proto'): ap.add_argument('--' + k)
    ap.add_argument('--out', default=None); ap.add_argument('--quiet', action='store_true'); a = ap.parse_args()
    J = open(a.jp, 'rb').read() if a.jp else None
    TJ = check_jp(J) if J else table('jp', 'jp_rev_a')
    if a.us: check_intl('us', 'us_eu', open(a.us, 'rb').read(), J, TJ)
    if a.gold: check_intl('gold', 'gold', open(a.gold, 'rb').read(), J, TJ)
    if a.kitty: check_kitty(open(a.kitty, 'rb').read(), J, TJ)
    if a.proto: check_proto(open(a.proto, 'rb').read())
    if a.out:
        with open(a.out, 'w', newline='', encoding='utf-8') as f:
            w = csv.writer(f, lineterminator='\n'); w.writerow(['rom', 'what', 'where', 'recorded', 'decoded', 'result']); w.writerows(ROWS)
    bad = [r for r in ROWS if r[5] != 'ok']
    for r in bad: print('DIFF %s | %s | %s\n   recorded: %s\n   decoded:  %s' % tuple(r[:5]))
    by = {}
    for r in ROWS: by.setdefault(r[0], [0, 0])[r[5] != 'ok'] += 1
    print('text_check: ' + ', '.join('%s %d checked, %d differ' % (k, v[0] + v[1], v[1]) for k, v in by.items()))
    sys.exit(1 if bad else 0)
