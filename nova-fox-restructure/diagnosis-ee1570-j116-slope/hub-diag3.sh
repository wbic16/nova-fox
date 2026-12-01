#!/bin/bash
set +e
echo "=== DIAG3 DAMAGE / HUM / MONSTERS ==="
cd ~/nf-repo || exit 1
G=builds/demo109/game3.js
echo "--- hurtPlayer definition ---"
grep -n "function hurtPlayer\|hurtPlayer =" "$G" | head
HL=$(grep -n "function hurtPlayer" "$G" | head -1 | cut -d: -f1); echo "hurt_line=$HL"
sed -n "${HL},$((HL+45))p" "$G"
echo "--- all hurtPlayer callers ---"
grep -n "hurtPlayer(" "$G"
echo "--- fall call context ---"
grep -n "BEAT-fall" "$G" | head
echo "--- monster damage amounts context (callers) ---"
for ln in $(grep -n "hurtPlayer(" "$G" | cut -d: -f1); do echo "== caller line $ln =="; sed -n "$((ln-6)),$((ln+2))p" "$G"; done
echo "--- nfWalkProbe / nfLegSlope / nfWalkFailLine ---"
grep -n "nfWalkProbe\|nfLegSlope\|nfWalkFailLine\|rift-slope" "$G" | head -30
for fn in nfWalkProbe nfLegSlope; do L=$(grep -n "function $fn\|$fn =" "$G" | head -1 | cut -d: -f1); echo "== $fn at $L =="; sed -n "${L},$((L+60))p" "$G"; done
echo "--- hum delta demo107->demo108 game3/world diff grep damage/hp/vel/terrain/monster ---"
diff builds/demo107/game3.js builds/demo108/game3.js > /tmp/d107-108-game3.diff; wc -l /tmp/d107-108-game3.diff
grep -n "hurt\|hp\|damage\|monster\|vel\|heightAt\|terrain" /tmp/d107-108-game3.diff || echo "NO MATCHES in game3 hum diff"
diff builds/demo107/world.js builds/demo108/world.js > /tmp/d107-108-world.diff; wc -l /tmp/d107-108-world.diff
grep -n "hurt\|hp\|damage\|monster\|vel\|heightAt\|terrain" /tmp/d107-108-world.diff || echo "NO MATCHES in world hum diff"
echo "--- hum hunks summary (diff headers only) ---"
grep -E "^@@" /tmp/d107-108-game3.diff
grep -E "^@@" /tmp/d107-108-world.diff
echo "--- hum functions in demo109 game3 ---"
grep -n "humNoteFoxAction\|function humTick\|humTick(" "$G" | head -20
HT=$(grep -n "function humTick" "$G" | head -1 | cut -d: -f1); echo "humTick_line=$HT"; sed -n "${HT},$((HT+40))p" "$G"
echo "--- monsters near probe path: spawns in nova around x -40..-20 z -20..-10 ---"
grep -n "spawnMonster\|monsters.push\|kind:" "$G" | head -40
grep -n "foxSnapBefore\|heal\|hp = \|hp=\|state.hp" "$G" | head -60
echo "--- harness: any hp reset/heal before slope leg? search cdp for hp/heal/setState near legs ---"
grep -n "hp\b\|heal" builds/demo109/cdp_test3.mjs | head -40
echo "=== DIAG3 DONE ==="
