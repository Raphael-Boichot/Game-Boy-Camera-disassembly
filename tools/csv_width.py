#!/usr/bin/env python3
"""Every row of every CSV file of the repository must have as many fields as its header.

  tools/csv_width.py      exit 1 and list the rows that do not (the consistency checker runs it, line `csvwidth`)

A comma left outside quotes shifts the fields after it, and csv.DictReader says nothing. source/ is left out (material kept as received).
"""
import csv, os, subprocess, sys
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ls = subprocess.run(['git', 'ls-files', '--cached', '--others', '--exclude-standard', '*.csv'], cwd=REPO, capture_output=True, text=True, check=True).stdout.split('\n')
bad = n = 0
for f in ls:
    if not f or f.startswith('source/') or not os.path.exists(os.path.join(REPO, f)): continue
    n += 1; w = None
    with open(os.path.join(REPO, f), encoding='utf-8', newline='') as fh:
        r = csv.reader(fh)
        for row in r:
            if not row or row[0].startswith('#'): continue
            if w is None: w = len(row)
            elif len(row) != w:
                bad += 1
                if bad <= 20: print('%s:%d: %d fields, the header has %d' % (f, r.line_num, len(row), w))
print('%d CSV files, %d rows of another width than their header' % (n, bad))
sys.exit(1 if bad else 0)
