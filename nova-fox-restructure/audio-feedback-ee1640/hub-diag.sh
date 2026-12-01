#!/bin/bash
set -u
echo '--- demo142 assets ---'
ls ~/nf-cadence-wt/builds/demo142/assets/ 2>/dev/null
ls ~/nf-cadence-wt/builds/demo142/assets/1630/ 2>/dev/null | head
echo '--- demo146 assets ---'
ls ~/nf-audio-wt/builds/demo146/assets/
ls ~/nf-audio-wt/builds/demo146/assets/1630/ | head -20
echo '--- who writes manifest.json ---'
grep -n 'manifest.json' ~/nf-audio-wt/builds/demo146/build3.py | head
grep -n 'manifest.json' ~/nf-audio-wt/builds/demo146/test3.mjs | head
echo '--- test3 around 5159 ---'
sed -n '5140,5175p' ~/nf-audio-wt/builds/demo146/test3.mjs
echo '--- baseline: does demo142 unit pass here? ---'
cd ~/nf-cadence-wt/builds/demo142 && timeout 120 node test3.mjs 2>&1 | tail -3
