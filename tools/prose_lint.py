#!/usr/bin/env python3
"""The prose rules of the Markdown files (CONTRIBUTING.md): the text states the current finding, in readable pieces.

  tools/prose_lint.py [--count]

Scans every tracked Markdown file except source/ and CLAUDE.md. Flags, outside code blocks:
  history   words of a progress note: "Not done", "Not checked", "so far", "at the time", "(was N)", "withdrawn", "previous README", "was renamed", "turned out", "I found"
  sentence  a sentence of more than 80 words
  paragraph a paragraph, list item or table cell of more than 250 words
A hit is fixed, or listed in docs/prose_allow.csv (file, rule, text, reason): `text` is the start of the flagged sentence or paragraph, or the words around the
history word, as printed here (empty = every hit of that rule in the file). An allowed line that matches nothing any more is an error too. Exit status 1 if anything is left."""
import collections, csv, os, re, subprocess, sys
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ALLOW = os.path.join(REPO, 'docs', 'prose_allow.csv')
HISTORY = re.compile(r'\bnot done\b|\bnot checked\b|\bso far\b|\bat the time\b(?! of\b)|\(was [0-9`][^)]{0,30}\)|\bwithdrawn\b|\bprevious README\b|\bwas renamed\b|\bturned out\b|\bI found\b', re.I)

def files():
    ls = subprocess.run(['git', 'ls-files', '--cached', '--others', '--exclude-standard', '*.md'], cwd=REPO, capture_output=True, text=True, check=True).stdout.split('\n')
    return sorted({f for f in ls if f and not f.startswith('source/') and os.path.basename(f) != 'CLAUDE.md' and os.path.exists(os.path.join(REPO, f))})

def blocks(text):
    """(line, text) of each paragraph, list item and table cell, code blocks and HTML comments left out"""
    text = re.sub(r'<!--.*?-->', lambda m: '\n' * m.group().count('\n'), text, flags=re.S); code, cur, start = None, [], 0
    for n, l in enumerate(text.split('\n') + [''], 1):
        l = re.sub(r'^\s*>\s?', '', l); t = l.strip(); m = re.match(r'(`{3,}|~{3,})', t)
        if code: code = None if m and t.startswith(code) else code; continue
        new = not t or m or t[0] in '#|' or l.startswith('    ') and not cur or re.match(r'([*+-]|\d+[.)])\s', t)
        if new and cur: yield start, ' '.join(cur); cur = []
        if m: code = m.group(1); continue
        if not t or l.startswith('    ') and new and not re.match(r'([*+-]|\d+[.)])\s', t): continue
        if t[0] == '|':
            for c in re.split(r'(?<!\\)\||<br>', t):
                if c.strip(' -:'): yield n, c.strip()
            continue
        if not cur: start = n
        cur.append(t)

def words(s): return len([w for w in re.sub(r'\]\([^)]*\)', ']', s).split() if re.search(r'\w', w)])

def scan():
    for f in files():
        for n, b in blocks(open(os.path.join(REPO, f), encoding='utf-8').read()):
            for m in HISTORY.finditer(b): yield f, n, 'history', re.sub(r'\s+', ' ', b[max(0, m.start() - 40):m.end() + 40]).strip()
            if words(b) > 250: yield f, n, 'paragraph', b[:80]
            for s in re.split(r'(?<=[.!?:;])[*_)"\u201d]*\s+(?=[*_(\[`"\u201c]*[A-Z0-9`(\[*])', b) if words(b) > 80 else ():
                if words(s) > 80: yield f, n, 'sentence', s[:80]

def check():
    """-> (open hits, stale allowances, number allowed)"""
    al = list(csv.DictReader(open(ALLOW, encoding='utf-8'))) if os.path.exists(ALLOW) else []; used = set(); left = []; ok = 0
    for f, n, r, t in scan():
        i = next((i for i, a in enumerate(al) if a['file'] == f and a['rule'] == r and a['text'] in t and a['reason'].strip()), None)
        if i is None: left.append((f, n, r, t))
        else: used.add(i); ok += 1
    return left, [a for i, a in enumerate(al) if i not in used], ok

if __name__ == '__main__':
    left, stale, ok = check()
    if '--count' in sys.argv:
        for k, v in sorted(collections.Counter((f, r) for f, _, r, _ in left).items()): print(v, *k)
    else:
        for h in left: print('%s:%d: %s: %s' % h)
    for a in stale: print('docs/prose_allow.csv: matches nothing: %(file)s, %(rule)s, %(text)s' % a)
    print('%d hits left, %d allowed, %d stale allowances' % (len(left), ok, len(stale))); sys.exit(bool(left or stale))
