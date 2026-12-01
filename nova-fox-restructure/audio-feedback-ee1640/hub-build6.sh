#!/bin/bash
set -u
cp /tmp/audiofx.js ~/nf-audio-wt/builds/demo146/audiofx.js
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 build3.py --lite > /tmp/build146.log 2>&1
echo "build exit: $?"
tail -8 /tmp/build146.log
ls assets/1630/ | head
echo '--- unit ---'
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -4 /tmp/unit146.log
grep '^FAIL' /tmp/unit146.log | head -20
