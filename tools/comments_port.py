#!/usr/bin/env python3
"""Carry the comment layer of the Japanese master to another build (ROADMAP item 16, 2026-12-06).

  tools/comments_port.py us|gold|kitty [--out FILE]      (tools/check_repo_consistency.py compares a fresh run with the committed file)

us / gold: every row of roms/jp_rev_a/disasm/comments_jp.csv whose address the instruction map of the build
(roms/<folder>/port/code_map_<tag>.csv: bank, jp, other, kind) carries to an instruction of the build; a header row also needs the
label at the mapped address to exist in the build's symbol file (it takes that label). kitty: header rows only, through
roms/hello_kitty/disasm/jp_counterparts_kitty.csv (relation same / near: the Kitty routine is a copy or a near copy of the Japanese
one; `near` rows say so in the text); the step and trailing rows too for a `same` routine whose instructions are the same (basis
code exact, or code masked without the rows that quote a 4-digit address). A backquoted name the build does not have loses its backquotes and gets "(Japanese ROM)".
Writes roms/<folder>/disasm/comments_<tag>.csv (generated: edit the Japanese layer, or add rows after the generated ones in
comments_<tag>_own.csv, which this tool appends unchanged; an own row replaces the carried row of the same bank, address and place).
"""
import csv, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
tag = sys.argv[1]; OUT = sys.argv[sys.argv.index('--out') + 1] if '--out' in sys.argv else None
F = dict(us='us_eu', gold='gold', kitty='hello_kitty')[tag]; D = os.path.join(REPO, 'roms', F)
SYM = dict(us='gbcam_us.sym', gold='gbcam_gold.sym', kitty='pocketcamera_kitty.sym')[tag]
jp = list(csv.DictReader(open(os.path.join(REPO, 'roms', 'jp_rev_a', 'disasm', 'comments_jp.csv'), encoding='utf-8')))
at, names = {}, set()
for l in open(os.path.join(D, SYM)):
    m = re.match(r'^([0-9a-fA-F]{2}):([0-9a-fA-F]{4}) (\S+)', l)
    if m: at.setdefault((int(m.group(1), 16), int(m.group(2), 16)), m.group(3)); names.add(m.group(3))
sys.path.insert(0, HERE); import source_comments
names |= source_comments.known_names(os.path.join(D, 'src'))         # labels, RAM, constants and hardware names of the build's tree
def fix(text):
    return re.sub(r'`([A-Za-z_][\w.]*)`', lambda m: m.group(0) if (m.group(1) in names or m.group(1).islower()) else '%s (Japanese ROM)' % m.group(1), text)
out = []
if tag in ('us', 'gold'):
    cm = {}
    for r in csv.DictReader(open(os.path.join(D, 'port', 'code_map_%s.csv' % tag))):
        cm[(int(r['bank'], 16), int(r['jp'], 16))] = int(r['other'], 16)
    jplab = {}
    for r in jp:
        if r['place'] == 'header': jplab[r['label']] = (int(r['bank'], 16), int(r['addr'], 16))
    lab_of = {}
    for r in jp:
        b, a = int(r['bank'], 16), int(r['addr'], 16)
        if (b, a) not in cm: continue
        o = cm[(b, a)]
        if r['place'] == 'header':
            lab = at.get((b, o))
            if not lab: continue
            lab_of[r['label']] = lab
        else:
            lab = lab_of.get(r['label'])
            if not lab: continue
        out.append(['%02X' % b, '%04X' % o, r['place'], lab, r['tag'], fix(r['text'])])
else:
    hdr = {r['label']: r for r in jp if r['place'] == 'header'}
    body = {}
    for r in jp:
        if r['place'] != 'header': body.setdefault(r['label'], []).append(r)
    for r in csv.DictReader(open(os.path.join(D, 'disasm', 'jp_counterparts_kitty.csv'), encoding='utf-8')):
        if r['relation'] not in ('same', 'near') or r['jp_name'] not in hdr: continue
        h = hdr[r['jp_name']]
        t = fix(h['text']) + (' // (Text of the Japanese counterpart `%s`, a near copy of this routine: check the differences.)' % r['jp_name'] if r['relation'] == 'near' else '')
        t = t.replace('`%s`' % r['jp_name'], r['jp_name']) if r['jp_name'] not in names else t
        out.append([r['bank'].upper(), r['addr'].upper(), 'header', r['name'], h['tag'], t])
        # step and trailing rows: only into a copy with the same instructions (basis "code exact" or "code masked", so every
        # instruction sits at the same offset from the label); in a masked copy the 16-bit operands differ, so a row quoting a
        # 4-digit address is left out
        exact, masked = r['basis'].startswith('code exact'), r['basis'].startswith('code masked')
        if r['relation'] != 'same' or not (exact or masked): continue
        delta = int(r['addr'], 16) - int(h['addr'], 16)
        for s in body.get(r['jp_name'], []):
            if masked and re.search(r'\$[0-9A-Fa-f]{4}\b', s['text']): continue
            out.append([r['bank'].upper(), '%04X' % (int(s['addr'], 16) + delta), s['place'], r['name'], s['tag'], fix(s['text'])])
own = os.path.join(D, 'disasm', 'comments_%s_own.csv' % tag)
if os.path.exists(own):          # an own row replaces a carried row at the same (bank, address, place): a build's routine that kept the Japanese name but changed (2026-12-13)
    mine = [x for x in csv.reader(open(own, encoding='utf-8'))][1:]
    keys = {(x[0].upper(), x[1].upper(), x[2]) for x in mine}
    out = [x for x in out if (x[0].upper(), x[1].upper(), x[2]) not in keys] + mine
w = csv.writer(open(OUT or os.path.join(D, 'disasm', 'comments_%s.csv' % tag), 'w', encoding='utf-8', newline=''), lineterminator='\n')
w.writerow(['bank', 'addr', 'place', 'label', 'tag', 'text']); w.writerows(out)
print('comments_port %s: %d rows (%d headers), own rows included' % (tag, len(out), sum(x[2] == 'header' for x in out)))
