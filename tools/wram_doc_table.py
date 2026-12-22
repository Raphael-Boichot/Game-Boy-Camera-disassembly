#!/usr/bin/env python3
"""The coverage table of docs/02_wram_hram_map.md §2.0, counted from the object tables of §2.4-§2.10.

  tools/wram_doc_table.py [--check]      rewrites the count cells of the table (or exits 1 when one differs)

An object table is one whose last column is headed `St` (the mode table of §2.3 is not one); the status of a row is the first C, I, U or ? of that cell. The row count
in the title of each object table (`Object table (N rows`) is compared and rewritten too.
"""
import collections, os, re, sys
P = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'docs', '02_wram_hram_map.md')
def cells(l): return [x.strip() for x in re.split(r'(?<!\\)\|', l.strip().strip('|'))]
def counts(text):
    C, sec, on = collections.OrderedDict(), None, False
    for l in text.split('\n'):
        m = re.match(r'### (2\.\d+) ', l)
        if m: sec = m.group(1)
        if not l.startswith('|'): on = None; continue
        c = cells(l)
        if on is None: on = c[-1] == 'St'; continue
        if on and sec != '2.3' and not set(l) <= set('|-: '): C.setdefault(sec, collections.Counter())[re.search(r'[CIU?]', c[-1]).group(0)] += 1
    return C
def rewrite(text):
    C = counts(text); tot = sum(C.values(), collections.Counter())
    for s, c in C.items():
        text, n = re.subn(r'(?m)^(\| .* \| §%s \|) .*$' % re.escape(s), lambda m: '%s %d | %s |' % (m.group(1), sum(c.values()), ' | '.join(str(c[k]) for k in 'CIU?')), text)
        if n != 1: raise SystemExit('docs/02 §2.0: %d rows for §%s' % (n, s))
        a = text.index('### %s ' % s); b = text.find('\n### ', a + 1); b = len(text) if b < 0 else b
        text = text[:a] + re.sub(r'(Object table \()[\d,]+( rows)', lambda m: '%s%d%s' % (m.group(1), sum(c.values()), m.group(2)), text[a:b], count=1) + text[b:]
    return re.sub(r'(?m)^\| \*\*total\*\* \| \| .*$', '| **total** | | **%d** | %s |' % (sum(tot.values()), ' | '.join('**%d**' % tot[k] for k in 'CIU?')), text)
if __name__ == '__main__':
    t = open(P, encoding='utf-8').read(); u = rewrite(t)
    if '--check' in sys.argv: sys.exit('docs/02 §2.0: the coverage table is stale (rerun tools/wram_doc_table.py)' if t != u else 0)
    open(P, 'w', encoding='utf-8').write(u)
