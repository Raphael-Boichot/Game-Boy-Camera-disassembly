#!/usr/bin/env python3
"""The comment layer of a source tree (docs §1.4).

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
import csv, os, re, sys, textwrap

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


_INS = re.compile(r'^\s+([a-z_]+)\b\s*(.*?)\s*(?:;.*)?$')
_IDENT = re.compile(r'[A-Za-z_][\w.]*')
_REG = {'a', 'b', 'c', 'd', 'e', 'h', 'l', 'af', 'bc', 'de', 'hl', 'sp', 'z', 'nz', 'nc', 'hli', 'hld'}
LIST = 8                                  # names listed per line before "+ N more"


def _ram_names(out):
    names = set()
    for f in os.listdir(out):
        if f.startswith('ram_') and f.endswith('.inc'):
            for l in open(os.path.join(out, f), encoding='utf-8'):
                m = re.match(r'^\s*DEF\s+([A-Za-z_]\w*)\s+EQU\b', l)
                if m: names.add(m.group(1))
    return names


def xref(out, screens=None):
    """the cross-references of every global label of the tree, read from its bank files (the lighter level of item 16):
    -> {label: [lines]}. Code: who calls / jumps to it, what it calls, the RAM it reads and writes; data: format and size, who
    copies it (farcopy), who takes its address, the tables that list it."""
    banks = {}
    for f in sorted(os.listdir(out)):
        m = re.match(r'bank_([0-9a-f]{3})\.asm$', f)
        if m: banks[int(m.group(1), 16)] = open(os.path.join(out, f), encoding='utf-8').read().split('\n')
    labels, body = {}, {}                    # label -> (bank, line); label -> its lines (up to the next global label)
    for b, L in banks.items():
        cur = None
        for i, l in enumerate(L):
            g = _GLOBAL.match(l)
            if g and not g.group(1).startswith('jr_'): cur = g.group(1); labels[cur] = (b, i); body[cur] = []; continue
            if cur: body[cur].append(l)
    ram = _ram_names(out)
    called, jumped, addr, tables, copied = ({} for _ in range(5))
    calls, reads, writes, uses, kind = {}, {}, {}, {}, {}
    def add(d, k, v):
        lst = d.setdefault(k, [])
        if v not in lst: lst.append(v)
    for lab, lines in body.items():
        n_ins = 0; data = []
        for l in lines:
            m = _INS.match(l)
            if not m: continue
            mn, ops = m.group(1), m.group(2)
            ids = [x for x in _IDENT.findall(ops) if x not in _REG and not re.match(r'^[0-9]', x)]
            if mn in ('db', 'dw', 'dwb', 'dl'):
                data.append(l)
                for x in ids:
                    if x in labels and x != lab: add(tables, x, lab)
                continue
            n_ins += 1
            if mn in ('call', 'farcall'):
                for x in ids:
                    if x in labels: add(called, x, lab); add(calls, lab, x)
            elif mn in ('jp', 'jr'):
                for x in ids:
                    if x in labels and x != lab: add(jumped, x, lab)
            elif mn == 'farcopy':
                parts = [p.strip() for p in ops.split(',')]
                if len(parts) >= 4 and parts[1] in labels:
                    add(copied, parts[1], '%s (to %s, %s bytes)' % (lab, parts[2], parts[3]))
                if parts and parts[0] in labels: add(calls, lab, parts[0])
            elif mn in ('ld', 'ldh'):
                dst, _, src = ops.partition(',')
                for x in _IDENT.findall(dst):
                    if x in ram: add(writes, lab, x)
                for x in _IDENT.findall(src):
                    if x in ram: add(reads if '[' in src else uses, lab, x)
                    elif x in labels and x != lab: add(addr, x, lab)
            else:
                for x in ids:
                    if x in ram: add(reads, lab, x)
        kind[lab] = ('code', n_ins) if n_ins else ('data', data)
    def names(lst):
        lst = sorted(lst, key=lambda s: s.lower())
        return ', '.join(lst[:LIST]) + (' (+ %d more)' % (len(lst) - LIST) if len(lst) > LIST else '')
    res = {}
    for lab in labels:
        out_l = []
        k = kind.get(lab, ('code', 0))
        b, i = labels[lab]
        if k[0] == 'data':
            inc = next((re.search(r'INCBIN "[^"]*\.(\w+)" ; \$[0-9A-F]{4}, (\d+) bytes', l) for l in body[lab] if 'INCBIN' in l), None)
            if inc:
                ext, size = inc.group(1), int(inc.group(2))
                fmt = {'2bpp': '2bpp tiles, %d tiles' % (size // 16), 'tilemap': 'tile map, %s' % ('%d rows of 32' % (size // 32) if size % 32 == 0 else '%d bytes' % size)}.get(ext, 'binary')
                out_l.append('Data: %s (%d bytes, INCBIN)' % (fmt, size))
            elif k[1]:
                cnt = 0
                for l in k[1]:
                    m = _INS.match(l); w = {'db': 1, 'dw': 2, 'dwb': 3, 'dl': 4}[m.group(1)]
                    cnt += w * len([p for p in m.group(2).split(',') if p.strip()]) if m.group(1) != 'dwb' else 3
                out_l.append('Data: %d bytes' % cnt)
            if lab in copied: out_l.append('Copied by: ' + names(copied[lab]))
            # where it shows: the mode states among its loaders, or among their callers (up to three levels)
            loaders = [c.split(' (')[0] for c in copied.get(lab, [])] + addr.get(lab, []) + tables.get(lab, [])
            seen, front, ms = set(loaders), list(loaders), set()
            for _ in range(4):
                nxt = []
                for x in front:
                    m = re.match(r'^Mode([0-9A-F]{2})_State([0-9A-F]{2})', x)
                    if m: ms.add((m.group(1), m.group(2))); continue
                    for y in called.get(x, []) + jumped.get(x, []) + addr.get(x, []) + tables.get(x, []):
                        if y not in seen: seen.add(y); nxt.append(y)
                front = nxt
            if ms:
                sh = ['mode $%s state $%s%s' % (a, b, ' (%s)' % screens[(a, b)] if screens and (a, b) in screens else '') for a, b in sorted(ms)]
                out_l.append('Shown on: ' + ', '.join(sh[:6]) + (' (+ %d more)' % (len(sh) - 6) if len(sh) > 6 else ''))
        else:
            if lab in called: out_l.append('Called by: ' + names(called[lab]))
            if lab in jumped: out_l.append('Jumped to from: ' + names(jumped[lab]))
            if lab in calls: out_l.append('Calls: ' + names(calls[lab]))
            if lab in reads: out_l.append('Reads: ' + names(reads[lab]))
            if lab in writes: out_l.append('Writes: ' + names(writes[lab]))
            if lab in uses: out_l.append('Takes the address of: ' + names(uses[lab]))
        if lab in addr: out_l.append('Address taken by: ' + names(addr[lab]))
        if lab in tables: out_l.append('Listed in: ' + names(tables[lab]))
        if not any(x.startswith(('Called', 'Jumped', 'Copied', 'Address', 'Listed')) for x in out_l):
            out_l.append('No reference in the code (reached by fall-through, a computed jump, or not at all).')
        res[lab] = out_l
    return res


def _xref_lines(lines):
    out = ['; -- cross-references, generated from the code --']
    for x in lines:
        w = textwrap.wrap(x, WRAP, subsequent_indent='    ')
        out += ['; ' + y for y in w]
    return out


def apply(out, csv_path):
    """merge csv_path into the bank files of `out`, with the generated cross-references of every global label; -> stats dict"""
    st = dict(comment_rows=0, comment_headers=0, comment_steps=0, comment_trailing=0, xref_headers=0)
    rows = list(csv.DictReader(open(csv_path, encoding='utf-8'))) if os.path.exists(csv_path) else []
    for r in rows:
        if None in r: sys.exit('source_comments: %s: a comma without quotes in the row %s:%s %r' % (csv_path, r['bank'], r['addr'], r))
    names = known_names(out)
    scr = {}
    d = os.path.dirname(csv_path)
    for f in os.listdir(d) if os.path.isdir(d) else []:
        if f.startswith('screen_names_') and f.endswith('.csv'):
            for r in csv.DictReader(open(os.path.join(d, f), encoding='utf-8')): scr[(r['mode'].upper(), r['state'].upper())] = r['name']
    XR = xref(out, scr)
    by_bank = {int(f[5:8], 16): [] for f in os.listdir(out) if re.match(r'bank_[0-9a-f]{3}\.asm$', f)}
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
        first = {}                                # label -> the first address in its block (None: no address comment)
        for ad_, lab_ in sorted(owner.items()):
            first.setdefault(lab_, ad_)
        owner_at = lambda lab_: first.get(lab_)
        hand = {}                                  # label -> index of its hand-written header block
        for n, r in rs:
            ad = int(r['addr'], 16)
            if r['place'] == 'header':                # placed by its label (a table of `dw` rows has no address comments); the address is checked when there is one
                if glob_at.get(r['label']) is None or (owner_at(r['label']) is not None and owner_at(r['label']) < ad):
                    raise SystemExit('%s:%d: %s is not the label at %02X:%04X' % (csv_path, n, r['label'], bank, ad))
                j = glob_at[r['label']]
                while j > 0 and L[j - 1].startswith(';'): j -= 1       # above the label's note (the evidence) and tag
                if j in before: raise SystemExit('%s:%d: two blocks at the same place' % (csv_path, n))
                before[j] = ['', FRAME, '; ' + r['label']] + ['; ' + x if x else ';' for x in _lines(r['text'], r['tag'])] + [FRAME]
                hand[r['label']] = j; st['comment_headers'] += 1
            else:
                if ad not in where: raise SystemExit('%s:%d: no instruction or data line at %02X:%04X' % (csv_path, n, bank, ad))
                i = where[ad]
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
        for lab, gi in glob_at.items():           # every global label: its generated cross-references, in its header block
            xl = _xref_lines(XR.get(lab, []))
            if lab in hand: j = hand[lab]; before[j] = before[j][:-1] + xl + [FRAME]
            else:
                j = gi
                while j > 0 and L[j - 1].startswith(';'): j -= 1
                before[j] = ['', FRAME, '; ' + lab] + xl + [FRAME] + before.get(j, [])
            st['xref_headers'] += 1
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
