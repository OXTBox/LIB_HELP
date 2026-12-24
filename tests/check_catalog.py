#!/usr/bin/env python3
"""every help file the catalogue names exists beside this folder.   python3 -I tests/check_catalog.py"""
import os, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rows = [l.rstrip('\n').split('\t') for l in open(os.path.join(HERE, 'catalog.tsv'), encoding='utf-8') if l.strip() and l[0] != '#'][1:]
bad = [r for r in rows if len(r) != 4 or not os.path.isfile(os.path.join(os.path.dirname(HERE), r[2]))]
for r in bad:
    print('FAIL', r)
print('%d of %d help files found' % (len(rows) - len(bad), len(rows)))
sys.exit(bool(bad))
