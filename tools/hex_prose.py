"""Hexadecimal numbers in the prose of the docs and READMEs are written 0x00, not $00 (owner, 2026-12-20).

What is prose: every hand-written Markdown file of docs/, the top-level .md files, skills/*/SKILL.md and every README.md, outside
  * fenced code blocks, except ```mermaid (a diagram's labels are prose) and the untagged blocks that are not mostly assembly
    (pseudo-code, tables);
  * inline code that is assembly: a span with an SM83 / rgbasm mnemonic or directive keeps the rgbasm syntax ($), as the
    generated source does.
The generated Markdown files (the WRAM / SRAM maps and indexes, the doubts lists, the coverage reports, the TCRF checklist) are not
in the list: their generators write them.  The .asm source and the CSV tables keep $, which is what rgbasm reads.

usage: hex_prose.py [--fix]      without --fix: list the files that still hold a $ number in prose and exit 1 if any"""
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GENERATED = ('docs/rom_layout.md', 'docs/rom_coverage.md', 'docs/screens_bgb.md')
HEX = re.compile(r'\$([0-9A-Fa-f]{1,8}(?:x{1,4}|n)?|x{2,4})(?![0-9A-Za-z_])')                    # $C5xx, $A00n: placeholders
ASM = re.compile(r'\b(ld|ldh|ldi|ldd|jp|jr|call|rst|ret|reti|cp|and|or|xor|add|adc|sub|sbc|inc|dec|bit|res|set|push|pop|swap|rl|rlc|rr|rrc|'
                 r'sla|sra|srl|halt|nop|di|ei|db|dw|ds|farcopy|farcall|SECTION|INCBIN|INCLUDE|HIGH|LOW|BANK|EQU|DEF)\b')


def files():
    out = subprocess.run(['git', 'ls-files', '*.md'], cwd=ROOT, capture_output=True, text=True).stdout.split()
    keep = []
    for f in out:
        if f in GENERATED:
            continue
        if f.startswith('docs/') or '/' not in f or os.path.basename(f) == 'README.md' or re.match(r'skills/[^/]+/SKILL\.md$', f):
            keep.append(f)
    return keep


def convert_span(code):
    return code if ASM.search(code) else HEX.sub(lambda m: '0x' + m.group(1), code)


def convert_text(line):
    """Outside fences: convert plain text and the inline code spans that are not assembly."""
    out = []; i = 0
    for m in re.finditer(r'(`+)(.+?)\1', line):
        out.append(HEX.sub(lambda h: '0x' + h.group(1), line[i:m.start()]))
        raw = line[max(0, m.start() - 4):m.start()] == 'raw '                  # 'no raw `[$D5CE]`': the assembly text itself
        out.append(m.group(1) + (m.group(2) if raw else convert_span(m.group(2))) + m.group(1))
        i = m.end()
    out.append(HEX.sub(lambda h: '0x' + h.group(1), line[i:]))
    return ''.join(out)


def convert(text):
    lines = text.split('\n'); fence = None; block = []
    for k, line in enumerate(lines):
        m = re.match(r'\s*(```+|~~~+)(\w*)', line)
        if m:
            if fence is None:
                fence = m.group(2) or 'plain'; block = []
            elif line.strip().startswith(m.group(1)[:3]):
                hexl = [j for j in block if HEX.search(lines[j])]
                if fence == 'mermaid' or (fence == 'plain' and 2 * sum(1 for j in hexl if ASM.search(lines[j])) <= len(hexl)):
                    for j in hexl:                                    # a diagram, or pseudo-code / a table that is not mostly assembly
                        lines[j] = HEX.sub(lambda h: '0x' + h.group(1), lines[j])
                fence = None
            continue
        if fence is None:
            lines[k] = convert_text(line)
        else:
            block.append(k)
    return '\n'.join(lines)


if __name__ == '__main__':
    fix = '--fix' in sys.argv; bad = 0
    for f in files():
        p = os.path.join(ROOT, f); t = open(p, encoding='utf-8').read(); n = convert(t)
        if n != t:
            bad += 1
            if fix:
                open(p, 'w', encoding='utf-8').write(n)
            else:
                print('%s: %d $ numbers in prose' % (f, sum(1 for a, b in zip(t.split('\n'), n.split('\n')) if a != b)))
    print('%s %d files' % ('fixed' if fix else 'to fix:', bad))
    sys.exit(1 if bad and not fix else 0)
