#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 build3.py --lite > /tmp/build146.log 2>&1
echo "build exit: $?"
tail -12 /tmp/build146.log
ls assets/1630/ | head
echo '--- unit ---'
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -5 /tmp/unit146.log
grep -c '^FAIL' /tmp/unit146.log || true
grep '^FAIL' /tmp/unit146.log | head -20
