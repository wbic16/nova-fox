#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
grep -n 'function playBeat\|playBeat =' game3.js | head
line=$(grep -n 'function playBeat' game3.js | head -1 | cut -d: -f1)
if [ -n "$line" ]; then s=$((line)); e=$((line+30)); sed -n "${s},${e}p" game3.js; fi
echo '===== stepThermal ====='
line2=$(grep -n 'function stepThermal' game3.js | head -1 | cut -d: -f1)
if [ -n "$line2" ]; then s=$((line2)); e=$((line2+40)); sed -n "${s},${e}p" game3.js; fi
echo '===== fight events roar ====='
sed -n '6740,6770p' game3.js
echo '===== hum engine core ====='
sed -n '1700,1900p' game3.js
