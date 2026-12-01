#!/bin/bash
set +e
cd ~/nf-xs1-ee1588/builds/demo117 || exit 9
python3 /home/wbic16/fix1-xs1.py; echo "fix_exit=$?"
node test3.mjs > /tmp/xs1-unit2.txt 2>&1; echo "unit_exit=$?"
grep -cE "XS-1 pin" /tmp/xs1-unit2.txt
grep -E "FAIL" /tmp/xs1-unit2.txt; tail -3 /tmp/xs1-unit2.txt
cd ~/nf-xs1-ee1588
git status --porcelain | head -20
git diff --stat | tail -5
