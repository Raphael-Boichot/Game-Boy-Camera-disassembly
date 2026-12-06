#!/usr/bin/env python3
"""The comment layer of a source tree (ROADMAP item 16, the commenting pass; 2026-12-06).

The comments live in one CSV per ROM, `roms/<folder>/disasm/comments_<tag>.csv`, so that a regeneration of src/ keeps them;
tools/make_source.py merges them as its last step (`apply`). The label notes of sym_names_*.csv stay above each label as the
evidence; the comments say what the code does.

Columns: bank, addr (ROM address of an instruction or data block, hex), place, label, tag, text.
  place   header    a framed block before the label at `addr` (`label` = that label): what the routine or data does, its inputs
                    and outputs, what it changes, its callers, the doc section
          step      a comment block before the instruction at `addr` (above its local label if it has one): one logical step
          trailing  a comment at the end of the instruction line at `addr`, after its address: `; $4012  text`
  label   the routine the row belongs to: the label itself for a header, the nearest global label above `addr` otherwise (checked)
  tag     C (code-traced, observed, measured) or I (inferred); `?` for open. Shown in the source after I and ? text only:
          an unmarked comment is C.
  text    ` // ` starts a new line (headers: "In:", "Out:" ...). Names in backquotes must be labels, RAM or constant names of
          the tree (checked; all-lowercase words such as `jr` are taken as code, not names).
Checks (a failure stops the generator): every row lands on an instruction or data line of its bank, once; a header's label is
at its address; a step's or trailing row's label is the routine it falls in; every backquoted name exists.
"""
import csv, os, re, textwrap

FRAME = '; ' + '=' * 112
WRAP = 112
_ADDR = re.compile(r'; \$([0-9A-Fa-f]{4})\b')
_GLOBAL = re.compile(r'^([A-Za-z_][\w.]*)::?\s*(?:;.*)?$')


def _lines(text, tag):
    out = []
    for para in text.split(' // '):
        out += textwrap.wrap(para.strip(), WRAP) or ['']
    if tag in ('I', '?'): out[-1] += ' (%s)' % tag
    return out


def known_names(out):
    """labels of the tree's .asm files, RAM and constant names of its .inc files"""
    names = set()
    for f in os.listdir(out):
        if not (f.endswith('.asm') or f.endswith('.inc')): continue
        for l in open(os.path.join(out, f), encoding='utf-8'):
            m = re.match(r'^([A-Za-z_][\w.]*)::?', l) or re.match(r'^\s*(?:DEF\s+)?([A-Za-z_]\w*)\s+(?:EQU|EQUS|=|RB|RW|DS|DB|DW)\b', l, re.I) \
                or re.match(r'^\s*(?:DEF\s+)?([A-Za-z_]\w*)\s*(?:::?|EQU)', l)
            if m: names.add(m.group(1))
    return names


def apply(out, csv_path):
    """merge csv_path into the bank files of `out`; -> stats dict (empty layer: zeros)"""
    st = dict(comment_rows=0, comment_headers=0, comment_steps=0, comment_trailing=0)
    if not os.path.exists(csv_path): return st
    rows = list(csv.DictReader(open(csv_path, encoding='utf-8')))
    names = known_names(out)
    by_bank = {}
    for n, r in enumerate(rows, 2):
        if r['place'] not in ('header', 'step', 'trailing'): raise SystemExit('%s:%d: place %r' % (csv_path, n, r['place']))
        if r['tag'] not in ('C', 'I', '?'): raise SystemExit('%s:%d: tag %r' % (csv_path, n, r['tag']))
        for q in re.findall(r'`([A-Za-z_][\w.]*)`', r['text']):
            if q not in names and not q.islower(): raise SystemExit('%s:%d: `%s` is not a label, RAM or constant name of %s' % (csv_path, n, q, out))
        by_bank.setdefault(int(r['bank'], 16), []).append((n, r))
    for bank, rs in sorted(by_bank.items()):
        path = os.path.join(out, 'bank_%03x.asm' % bank)
        L = open(path, encoding='utf-8').read().split('\n')
        where, owner, cur = {}, {}, None          # address -> line index of the instruction / INCBIN; and the global label it falls in
        glob_at = {}                              # global label -> line index
        for i, l in enumerate(L):
            g = _GLOBAL.match(l)
            if g and not g.group(1).startswith('jr_'): cur = g.group(1); glob_at[cur] = i; continue
            m = _ADDR.search(l)
            if m and l.startswith(' '):
                ad = int(m.group(1), 16)
                if ad not in where: where[ad] = i; owner[ad] = cur
        before, after = {}, {}                    # line index -> lines inserted above it / text appended to it
        for n, r in rs:
            ad = int(r['addr'], 16)
            if ad not in where: raise SystemExit('%s:%d: no instruction or data line at %02X:%04X' % (csv_path, n, bank, ad))
            i = where[ad]
            if r['place'] == 'header':
                if owner[ad] != r['label'] or glob_at.get(r['label']) is None: raise SystemExit('%s:%d: %s is not the label at %02X:%04X' % (csv_path, n, r['label'], bank, ad))
                j = glob_at[r['label']]
                while j > 0 and L[j - 1].startswith(';'): j -= 1       # above the label's note (the evidence) and tag
                if j in before: raise SystemExit('%s:%d: two blocks at the same place' % (csv_path, n))
                before[j] = ['', FRAME, '; ' + r['label']] + ['; ' + x if x else ';' for x in _lines(r['text'], r['tag'])] + [FRAME]
                st['comment_headers'] += 1
            else:
                if owner[ad] != r['label']: raise SystemExit('%s:%d: %02X:%04X is in %s, not %s' % (csv_path, n, bank, ad, owner[ad], r['label']))
                if r['place'] == 'step':
                    j = i
                    while j > 0 and re.match(r'^jr_\w+:', L[j - 1]): j -= 1
                    ind = re.match(r'^(\s*)', L[i]).group(1)
                    blk = [ind + '; ' + x for x in _lines(r['text'], r['tag'])]
                    pre = [] if (j > 0 and (L[j - 1].strip() == '' or _GLOBAL.match(L[j - 1]))) else ['']
                    if j in before: before[j] = before[j] + blk
                    else: before[j] = pre + blk
                    st['comment_steps'] += 1
                else:
                    if i in after: raise SystemExit('%s:%d: two trailing comments on %02X:%04X' % (csv_path, n, bank, ad))
                    t = ' '.join(_lines(r['text'], r['tag'])); after[i] = t
                    st['comment_trailing'] += 1
            st['comment_rows'] += 1
        new = []
        for i, l in enumerate(L):
            if i in before: new += before[i]
            new.append(l + '  ' + after[i] if i in after else l)
        open(path, 'w', encoding='utf-8', newline='\n').write('\n'.join(new))
    return st


def figures(out):
    """routines with a header / named routines; comment lines inside code per instruction (the developers' rate: one block per ~13)"""
    hdr = rout = ins = blocks = trail = 0
    for f in sorted(os.listdir(out)):
        if not re.match(r'bank_[0-9a-f]{3}\.asm$', f): continue
        L = open(os.path.join(out, f), encoding='utf-8').read().split('\n')
        for i, l in enumerate(L):
            if _GLOBAL.match(l) and not l.startswith('jr_'): rout += 1
            if l == FRAME and (i == 0 or L[i - 1] == ''): hdr += 1          # the opening frame of a header block
            if l.startswith('    ') and _ADDR.search(l):
                ins += 1
                if re.search(r'; \$[0-9A-F]{4}  \S', l): trail += 1
            if l.startswith('    ;') and (i == 0 or not L[i - 1].startswith('    ;')): blocks += 1
    return dict(headers=hdr, labels=rout, lines=ins, step_blocks=blocks, trailing=trail)
