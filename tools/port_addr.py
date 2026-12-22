#!/usr/bin/env python3
"""The ROM addresses quoted in a text carried from the Japanese tables, rewritten for another build.

  tools/port_addr.py us|gold [--check]      rewrite (or compare) the notes of the port layer, const_names, const_types and ram_names
  tools/port_addr.py us|gold --scan         list the addresses of every table that still look Japanese

As a module: Addr(tag).text(text, bank) returns the text with its addresses in the other build. tools/comments_port.py uses it for the
comments, tools/port_l4.py for the constant and RAM tables.

A Japanese label that the build does not have (`Gfx_BB_AAAA_x`, `x_TblAAAA`, a renumbered state) becomes the build's label at the same place.
An address goes to the build's place of the same name when both symbol files hold it, else through the instruction map
(port/code_map_<tag>.csv), else through the byte map (port/map_segments_<tag>.csv). Read as addresses:
  * `BB:AAAA`, with the further addresses of a list or a range (`09:58EA / 593B`, `06:73EF-7477`, a range end is exclusive or not);
  * a bare or `$` four-digit number under $8000 (`table at 5466`), in the bank of the text or in bank 0, when it is the address of a
    Japanese label, or of a code instruction after a word that announces code (jp, call, copy site, callers ...).
Left alone: an address that follows `Japanese`, `JP`, `international ROM`, `README` or `cov:`; an operand of `ld bc,` (sprite positions); a value (`$7600 + 16 k`, `C >= $0030`). An address of a byte
that the build does not have gets `(Japanese ROM)` after it.
"""
import bisect, csv, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
FOLDER = dict(us='us_eu', gold='gold'); SYM = dict(us='gbcam_us.sym', gold='gbcam_gold.sym')
A4 = r'[0-9A-Fa-f]{4}'
def rd(p): return list(csv.DictReader(open(p, encoding='utf-8')))
def symfile(p):
    d = {}
    for l in open(p, encoding='utf-8'):
        m = re.match(r'^([0-9a-fA-F]{2}):([0-9a-fA-F]{4}) ([A-Za-z_]\S*)', l)
        if m: d.setdefault((int(m[1], 16), int(m[2], 16)), m[3])
    return d
class Addr:
    def __init__(self, tag):
        self.changes = []
        self.tag = tag; self.dir = os.path.join(REPO, 'roms', FOLDER[tag])
        self.jp = symfile(os.path.join(REPO, 'roms', 'jp_rev_a', 'pocketcamera_jp.sym')); self.other = symfile(os.path.join(self.dir, SYM[tag]))
        where = {}
        for k, n in self.other.items(): where.setdefault(n, k)
        self.named = {k: where[n][1] for k, n in self.jp.items() if n in where and where[n][0] == k[0]}; self.placed = {}
        # a name placed at another address and renamed with it (Gfx_BB_AAAA_x): the port layer says where it came from
        for r in rd(os.path.join(self.dir, 'disasm', 'layers', 'sym_names_%s_port.csv' % tag)):
            m = re.match(r'port JP ([0-9A-F]{2}):([0-9A-F]{4})', r['source'])
            if m and int(m[1], 16) == int(r['bank'], 16): self.placed[(int(m[1], 16), int(m[2], 16))] = int(r['addr'], 16)
        self.code = {}
        for r in rd(os.path.join(self.dir, 'port', 'code_map_%s.csv' % tag)): self.code[(int(r['bank'], 16), int(r['jp'], 16))] = int(r['other'], 16)
        self.seg = {}
        for r in rd(os.path.join(self.dir, 'port', 'map_segments_%s.csv' % tag)):
            if not r['other_start']: continue                  # bytes that this build does not have
            self.seg.setdefault(int(r['bank'], 16), []).append((int(r['jp_start'], 16), int(r['jp_end'], 16), int(r['other_start'], 16)))
    def addr(self, b, a, end=False):
        """the other build's address of the Japanese (bank, address); None when that byte is not in the build"""
        if a < 0x4000: b = 0
        k = (b, a)
        if k in self.named: return self.named[k]
        if k in self.code: return self.code[k]
        if k in self.placed: return self.placed[k]
        for s, e, o in self.seg.get(b, ()):
            if s <= a < e: return a - s + o
        if end:
            v = self.addr(b, a - 1)
            return None if v is None else v + 1
        return None
    @staticmethod
    def japanese(text, i):
        """the text before position i says that the address is the Japanese one"""
        return bool(re.search(r'(?:Japanese|\bJP\b|\bJapan\b|international ROM|README|cov:org|§|older builds, printer library)[^.;)]{0,75}$', text[max(0, i - 95):i]))
    def text(self, text, bank):
        rx = re.compile(r'(?<![0-9A-Za-z_@:+.])([0-9A-Fa-f]{2}):(' + A4 + r')(?![0-9A-Za-z_])((?:\s*(?:-|/|,| and | or )\s*' + A4 + r'(?![0-9A-Za-z_:]))*)'
                        r'|(?<![0-9A-Za-z_@:+.\-])(\$?)([0-7][0-9A-Fa-f]{3})(?![0-9A-Za-z_:])')
        def one(b, s, end=False):
            a = int(s, 16)
            if a >= 0x8000: return s
            t = self.addr(b, a, end)
            if t is None: raise LookupError
            return ('%04X' if not re.search('[a-f]', s) else '%04x') % t
        def sub(m):
            if self.japanese(text, m.start()) or re.match(r'[^.;()]{0,12}\((?:in the )?Japan', text[m.end():]): return m.group(0)
            if m.group(1):
                b = int(m.group(1), 16)
                if b > 0x3F: return m.group(0)
                try: r = m.group(1) + ':' + one(b, m.group(2)) + re.sub(r'(\s*(?:-|/|,| and | or )\s*)(' + A4 + ')', lambda q: q.group(1) + one(b, q.group(2), q.group(1).strip() == '-'), m.group(3))
                except LookupError: r = m.group(0) + ' (Japanese ROM)'            # one of its bytes is not in this build: the whole list or range stays the Japanese one
            else:
                a = int(m.group(5), 16); b = 0 if a < 0x4000 else bank
                if a < 0x0100 or b is None: return m.group(0)
                pre, post = text[max(0, m.start() - 30):m.start()], text[m.end():m.end() + 12]
                announced = re.search(r'(?:\b(?:jp|jr|call|calls|callers|called (?:by|from|at)|site|sites|via|at|table|tables|list|from|as|of|loop|copy|Table|see|same as|List|like|into|tail of|after)|[/,(]|\band|\d,)\s*$', pre)
                if re.search(r'ld bc,\s*$', pre): return m.group(0)                # a pair of byte values (a sprite position), not an address
                if re.match(r'\), of the mo|\s*[+x*]|\s*(?:bytes|px|hits|runs|B\b|x\b|frames)', post) or re.search(r'[<>=+*/-]=?\s*$', pre) and not re.search(r'[0-9A-F]{4}\s*[/-]\s*$', pre): return m.group(0)
                if m.group(4) and not (b and (b, a) in self.jp and announced): return m.group(0)
                if not m.group(4) and not ((b, a) in self.jp or ((b, a) in self.code and announced)): return m.group(0)
                try: r = m.group(4) + one(b, m.group(5))
                except LookupError: r = m.group(0) + ' (Japanese ROM)'
            if r != m.group(0): self.changes.append((text[max(0, m.start() - 35):m.end() + 12], m.group(0), r, m.group(1) is None))
            return r
        return self.labels(rx.sub(sub, text))
    def labels(self, text):
        """a Japanese label that this build does not have: the label of the build at the same place, when there is one"""
        if not hasattr(self, 'names'):
            self.names = set(self.other.values()); self.renamed = {}
            for (b, a), n in self.jp.items():
                if n in self.names: continue
                t = self.addr(b, a); m = None if t is None else self.other.get((b, t))
                if m and not re.match(r'(Call|Jump|jr|Data)_', m): self.renamed[n] = m
        return re.sub(r'(?<![\w.])[A-Z]\w*_\w+', lambda m: m[0] if m[0] not in self.renamed or self.japanese(text, m.start()) or text[m.end():m.end() + 16].startswith(' (Japanese') else self.renamed[m[0]], text)
def dump(p, rows, fields):
    import io
    s = io.StringIO(); w = csv.DictWriter(s, fieldnames=fields, lineterminator='\n'); w.writeheader(); w.writerows(rows); return s.getvalue()
JD = os.path.join(REPO, 'roms', 'jp_rev_a', 'disasm')
def tables(tag, A=None):
    """{path: text}: the carried tables with the Japanese notes translated"""
    A = A or Addr(tag); D = os.path.join(A.dir, 'disasm'); out = {}
    p = os.path.join(D, 'layers', 'sym_names_%s_port.csv' % tag); rows = rd(p); jp = {(int(r['bank'], 16), int(r['addr'], 16)): r for r in rd(os.path.join(JD, 'sym_names_jp.csv'))}
    for r in rows:
        m = re.match(r'port JP ([0-9A-F]{2}):([0-9A-F]{4})', r['source']); j = m and jp.get((int(m[1], 16), int(m[2], 16)))
        if j: r['note'] = A.text(j['note'], int(m[1], 16) or None)
    out[p] = dump(p, rows, list(rows[0]))
    for f, c in (('const_names', 'desc'), ('const_types', 'note')):
        rows = rd(os.path.join(JD, f + '_jp.csv'))
        for r in rows: r[c] = A.text(r[c], None)
        out[os.path.join(D, '%s_%s.csv' % (f, tag))] = dump(p, rows, list(rows[0]))
    p = os.path.join(D, 'ram_names_%s.csv' % tag); rows = rd(p); jr = rd(os.path.join(JD, 'ram_names_jp.csv'))
    if [(r['addr'], r['name']) for r in rows] != [(r['addr'], r['name']) for r in jr]: raise SystemExit('%s: not the rows of ram_names_jp.csv (rerun tools/port_l4.py)' % p)
    for r, j in zip(rows, jr): r['desc'] = A.text(j['desc'], None)
    out[p] = dump(p, rows, list(rows[0]))
    return out
def scan(tag, A=None):
    """addresses that hold a label in the Japanese ROM only, that byte being elsewhere in this build: [(file, key, address, name, place here)]"""
    A = A or Addr(tag); D = os.path.join(A.dir, 'disasm'); res = []
    tables(tag, A)                                                     # fills A.changes: the addresses this build got by translation (one can equal a Japanese label's)
    for r in rd(os.path.join(JD, 'comments_jp.csv')): A.text(r['text'], int(r['bank'], 16) or None)
    made = {t.upper() for c in A.changes for t in re.findall(r'[0-9A-Fa-f]{2}:[0-9A-Fa-f]{4}', c[2]) if '(Japanese' not in c[2]}
    here = set((b, a) for (b, _), a in A.code.items())
    for base, _, fs in list(os.walk(D)) + [(os.path.join(A.dir, 'assets'), [], ['layout_kind_overrides_%s.csv' % tag])]:
        for f in sorted(fs):
            if not f.endswith('.csv') or not re.match(r'(sym_names|sym_settled|comments|const_names|const_types|ram_names|state_names|state_shared|state_helpers|const_tables|layout_kind|rom_operands)', f): continue
            for r in rd(os.path.join(base, f)):
                for c in ('note', 'text', 'desc', 'evidence', 'basis'):
                    for m in re.finditer(r'(?<![0-9A-Za-z_@])(?<!dereferenced at )(?:([0-9A-Fa-f]{2}):|(?<!C )(?<!>= )(?<!< )\$)(' + A4 + r')(?![0-9A-Za-z_])(?! \+)', r.get(c) or ''):
                        if not m[1] and not (r.get('bank') and int(m[2], 16) >= 0x4000): continue        # a bare $AAAA: in the bank of the row
                        k = (int(m[1] or r['bank'], 16), int(m[2], 16))
                        t = A.addr(*k) if k in A.jp else None
                        if t is not None and t != k[1] and k not in A.other and not (k in here and k not in A.named) and not A.japanese(r[c], m.start()) \
                           and m.group(0).upper() not in made and '(Japanese ROM)' not in r[c][m.end():m.end() + 40]:
                            res.append((os.path.relpath(os.path.join(base, f), REPO), r.get('label') or r.get('name') or r.get('variable') or r.get('routine') or '', m.group(0), A.jp[k], '%02X:%04X' % (k[0], t), r[c][max(0, m.start() - 60):m.end() + 20]))
    return res
if __name__ == '__main__':
    tag = sys.argv[1]; A = Addr(tag)
    if '--scan' in sys.argv:
        s = scan(tag, A)
        for x in s: print(*x[:5], '|', x[5])
        print('%s: %d citation(s) of a Japanese address' % (tag, len(s))); sys.exit(1 if s else 0)
    bad = 0
    for p, t in tables(tag, A).items():
        cur = open(p, encoding='utf-8', newline='').read()
        if '--check' in sys.argv:
            if cur != t: print('stale: %s (rerun tools/port_addr.py %s)' % (os.path.relpath(p, REPO), tag)); bad = 1
        else: open(p, 'w', encoding='utf-8', newline='').write(t)
    print('%s: %d address(es) of the Japanese notes rewritten%s' % (tag, len(A.changes), ' (check)' if '--check' in sys.argv else ''))
    sys.exit(bad)
