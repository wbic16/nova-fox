#!/bin/bash
set -u
W=/tmp/nf176
echo "===== gravityStep def ====="
grep -rn "function gravityStep\|gravityStep =" $W/*.js $W/*.mjs | head
grep -n "GRAV_BASE\|FREE_MAG\|FREE_FREQ\|MAG_STOPS\|FREQ_STOPS" $W/game3.js | head -30
echo "===== dial section game3 9833-9950 ====="
sed -n '9833,9950p' $W/game3.js
echo "===== syncMonsterMeshes position source 6540,6620 ====="
sed -n '6540,6620p' $W/game3.js
echo "===== monster rendered Y helper ====="
grep -n "function monsterPos\|monsterBlockPos\|heightAt.*monster\|p = " $W/game3.js | sed -n '1,40p'
sed -n '6160,6215p' $W/game3.js
