#!/usr/bin/env python3
"""Every link to a heading (`file.md#anchor`) in the Markdown files must reach a heading that exists.

  tools/doc_anchors.py [--fix]      exit 1 and list the dead anchors (the consistency checker runs it, line `anchors`)

The anchors are computed as GitHub does: lower case, punctuation dropped, spaces to hyphens. --fix repairs docs/index.md: the link and
the title of each numbered row are rewritten from the heading that has this number.
"""
import os, re, subprocess, sys
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def title(h): return re.sub(r'\[([^\]]*)\]\([^)]*\)', r'\1', re.sub(r'<[^>]+>', '', h)).strip()
def slug(h): return re.sub(r'[^\w\- ]', '', title(h).lower()).replace(' ', '-')
def read(f): return open(os.path.join(REPO, f), encoding='utf-8').read()
def headings(f):
    out, code = [], False
    for l in read(f).split('\n'):
        if l.startswith('```'): code = not code
        m = re.match(r'#{1,6} (.*)$', l)
        if m and not code: out.append(m[1])
    return out
# inline links (with or without a title), reference definitions, HTML links
LINK = r'(?m)\]\(<?([^)#\s>]*)#([^)\s>]+)>?(?:\s+["\'][^)]*)?\)|^\s*\[[^\]]+\]:\s*<?([^#\s>]*)#([^\s>]+)|href=["\']([^"\'#]*)#([^"\']+)["\']'
def main():
    ls = subprocess.run(['git', 'ls-files', '--cached', '--others', '--exclude-standard', '*.md'], cwd=REPO, capture_output=True, text=True, check=True).stdout.split('\n')
    files = [f for f in ls if f and not f.startswith('source/') and os.path.exists(os.path.join(REPO, f))]
    H = {f: headings(f) for f in files}; A = {}
    for f in files:
        A[f] = set(); n = {}
        for h in H[f]:
            s = slug(h); A[f].add(s if s not in n else '%s-%d' % (s, n[s])); n[s] = n.get(s, 0) + 1
    if '--fix' in sys.argv:
        num = {(f, m[1]): h for f in files for h in H[f] for m in [re.match(r'(\d+(?:\.\d+)*)\.? ', h)] if m}
        def row(m):
            h = num.get(('docs/' + m['file'], m['num']))
            if not h: return m[0]
            return '%s[%s](%s#%s)' % (m['head'], re.sub(r'^\d+(?:\.\d+)*\.? ', '', title(h)), m['file'], slug(h))
        s = re.sub(r'(?m)^(?P<head>\| (?P<num>[\d.]+) \| (?:&nbsp;)*)\[.*\]\((?P<file>[\w.]+)#[^)]*\)', row, read('docs/index.md'))
        open(os.path.join(REPO, 'docs/index.md'), 'w', encoding='utf-8').write(s)
    dead, n = [], 0
    for f in files:
        for m in re.finditer(LINK, read(f)):
            m = [None] + [x for x in m.groups() if x is not None]
            if '://' in m[1]: continue
            t = os.path.normpath(os.path.join(os.path.dirname(f), m[1])) if m[1] else f
            if t in A:
                n += 1
                if m[2] not in A[t]: dead.append('%s: %s#%s' % (f, t, m[2]))
    for x in dead: print(x)
    print('%d links to headings, %d dead' % (n, len(dead)))
    return 1 if dead else 0
if __name__ == '__main__': sys.exit(main())
