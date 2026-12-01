#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
echo '===== thermal/melt function refs ====='
grep -n -E 'function (thermalTick|applyMelt|meltDeltaAt|foxInMelt)|const THERMAL|glass|fruit|setGlass|cool' world.js game3.js | sed -n '1,240p'
echo '===== world thermal region ====='
line=$(grep -n 'function thermalTick' world.js | head -1 | cut -d: -f1)
if [ -n "$line" ]; then start=$((line-80)); end=$((line+220)); sed -n "${start},${end}p" world.js; fi
echo '===== collect functions ====='
grep -n -E 'function (collectMeet|collectTick|collectReadBack|collect[A-Z])|collectMeet\(|collectTick\(' game3.js world.js | sed -n '1,200p'
echo '===== quest giver functions ====='
grep -n -E 'function (giverTick|quest|.*[Qq]uest.*)|giverTick\(|questComplete|quest.*complete|offer' game3.js questgivers.js | sed -n '1,260p'
echo '===== mp pulse functions ====='
grep -n -E 'function (mpPulse|.*[Pp]ulse.*)|mpPulse\(|lastHeal|pulsesSent' game3.js mp.js | sed -n '1,260p'
