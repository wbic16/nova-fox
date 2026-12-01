#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
wc -l build3.py
sed -n '540,600p' build3.py
echo '--- argv/env gates ---'
grep -n 'sys.argv\|environ\|NF_' build3.py | head -20
echo '--- how did demo141 build? check cadence docs ---'
grep -rn 'build3' ~/nf-cadence-wt/cadence/*.md 2>/dev/null | head -5
ls ~/nf-audio-wt/cadence/ 2>/dev/null | head
