#!/usr/bin/env python3
"""Every repository path written as code in a Markdown file (backticks, also inside a longer command, or a fenced block) must exist.

  tools/cited_files.py      exit 1 and list the paths that do not (the consistency checker runs it, line `cited`)

A path counts when its first part is a folder of the repository and it holds no wildcard or placeholder. It is looked for from the
top of the repository, then from the folder of the file that cites it. ABSENT lists the paths that are absent on purpose.
"""
import os, re, subprocess, sys
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ABSENT = {'coverage/saves': 'real cameras\' saves, supplied from outside', 'link_protocol/saves': 'link-exchange saves, supplied from outside',
          'roms/gbcam_us.gb': 'a ROM, supplied from outside', 'tcrf_check/saves': 'a link made for one run', 'source/Unused_graphics_TCRF': 'removed copies of web pages, cited as such',
          'roms/jp_rev_a/experiments/bgb_printer/print_features/unl_CE10238211_tagtest.sav': 'a save, not in the repository'}
PATH = r'(?<![\w./<>$*{}~:=-])([\w.+-]+/[\w./+-]*)(?![\w./+-]|[<>$*{}\[(])'
def main():
    ls = subprocess.run(['git', 'ls-files', '--cached', '--others', '--exclude-standard'], cwd=REPO, capture_output=True, text=True, check=True).stdout.split('\n')
    files = {f for f in ls if f and os.path.exists(os.path.join(REPO, f))}; known = set(files)
    for f in files:
        while os.path.dirname(f): f = os.path.dirname(f); known.add(f)
    top = {f.split('/')[0] for f in files if '/' in f}; n = 0; missing = []
    for f in sorted(files):
        if not f.endswith('.md') or f.startswith('source/'): continue
        fence = False
        for i, line in enumerate(open(os.path.join(REPO, f), encoding='utf-8'), 1):
            if line.lstrip().startswith('```'): fence = not fence; continue
            for m in re.finditer(PATH, line if fence else ' '.join(re.findall(r'`([^`]+)`', line))):
                p = m[1].rstrip('/.')
                if m[1].endswith('.') and line[line.find(m[1]) + len(m[1]):][:1] == '{': continue          # name.{csv,md}
                if p.split('/')[0] not in top or '..' in p: continue
                n += 1
                if p in known or os.path.normpath(os.path.join(os.path.dirname(f), p)) in known or any(p == a or p.startswith(a + '/') for a in ABSENT): continue
                missing.append('%s:%d: %s' % (f, i, p))
    for x in missing: print(x)
    print('%d paths cited in the Markdown files, %d missing' % (n, len(missing)))
    return 1 if missing else 0
if __name__ == '__main__': sys.exit(main())
