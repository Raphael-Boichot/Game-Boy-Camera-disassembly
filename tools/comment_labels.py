#!/usr/bin/env python3
"""Every label a comment cites must exist in the source tree the comment is in.

  tools/comment_labels.py      exit 1 and list the cited labels that do not (the consistency checker runs it, line `complabel`)

A word counts as a label when it starts with a capital and holds an underscore and a small letter (`Mode0F_CopyPieceToVram`). Accepted besides the labels of
the tree: a family (`Prn_Pkt*`), the beginning of an existing label (`Fx07_Zoom2x` for `Fx07_Zoom2x_GroupTop`), a screen (`Mode02_TakePhotos_State01`),
and, when the comment says it speaks of the Japanese ROM or of a former name, any label.
"""
import csv, glob, os, re, sys
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); bad = n = 0
WORD = re.compile(r'(?<![\w./])[A-Z][A-Za-z0-9]*_\w+\*?'); SCREEN = re.compile(r'Mode[0-9A-F]{2}_(\w+_)?State[0-9A-F]{2}$')
for tag, d in (('jp', 'jp_rev_a'), ('us', 'us_eu'), ('gold', 'gold'), ('kitty', 'hello_kitty'), ('proto', 'prototype_debagame')):
    S = set()
    for f in glob.glob(os.path.join(REPO, 'roms', d, 'src', '**', '*'), recursive=True):
        if not f.endswith(('.asm', '.inc')): continue
        for l in open(f, encoding='utf-8'):
            m = re.match(r'\s*(?:DEF\s+)?([A-Za-z_]\w+)(?:::?|\s+EQU\b)', l) or re.match(r'\s*MACRO\s+(\w+)', l)
            if m: S.add(m[1])
    starts = {'_'.join(p[:i]) for s in S for p in [s.split('_')] for i in range(2, len(p))}
    for r in csv.DictReader(open(os.path.join(REPO, 'roms', d, 'disasm', 'comments_%s.csv' % tag), encoding='utf-8')):
        if re.search(r'Japan|\bwas\b|old name', r['text']): continue
        for w in WORD.findall(r['text']):
            if not re.search('[a-z]', w): continue
            n += 1
            if w in S or w in starts or w.endswith('*') or SCREEN.match(w): continue
            bad += 1; print('%s %s:%s %s: no label %s' % (tag, r['bank'], r['addr'], r['label'], w))
print('%d labels cited in the comments, %d not in their source tree' % (n, bad))
sys.exit(1 if bad else 0)
