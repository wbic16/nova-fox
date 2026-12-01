#!/bin/bash
set -u
echo '===== character audio dir ====='
ls -la ~/nova-fox-character-audio/ | head -50
echo '===== MANIFEST ====='
cat ~/nova-fox-character-audio/MANIFEST.md 2>/dev/null | head -80
cd ~/nf-cadence-wt/builds/demo142 || exit 10
echo '===== build3.py parts/assets ====='
grep -n 'PARTS\|parts\|music\|narration\|assets\|MANIFEST\|sha256\|copy' build3.py | head -80
echo '===== GATE-RULES ====='
sed -n '1,120p' ../../GATE-RULES.md 2>/dev/null || find ~/nf-cadence-wt -maxdepth 2 -name 'GATE-RULES*' 2>/dev/null
