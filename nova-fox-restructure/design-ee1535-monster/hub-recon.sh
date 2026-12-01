#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
date -u; date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo
git ls-remote origin exo
git log --oneline -8
echo "tracked_dirty:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -30
echo "builds:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -10
echo "demo99 exists?"; ls -ld builds/demo99 2>&1
echo "demo100 exists?"; ls -ld builds/demo100 2>&1
echo "REBASE-NEEDED:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
T=builds/demo99
echo "TREE=$T"; ls "$T" | head -40; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs
grep -o "NF_SHIP_EE:[0-9]*" "$T/index.html" | sort | uniq -c
sha256sum "$T/index.html"; ls -l "$T/index.html"
echo "===ACCEL L380-400==="
grep -n "MONSTER_ACCEL" "$T/world.js" | head
sed -n '380,400p' "$T/world.js"
echo "===TABLES fight==="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE" "$T/world.js" | head -20
sed -n '510,560p' "$T/world.js"
echo "===PALETTES==="
grep -n "REALM_PALETTES" "$T/world.js" | head
sed -n '230,290p' "$T/world.js"
echo "===REALM_GEN==="
grep -n "REALM_GEN" "$T/world.js" | head
sed -n '890,980p' "$T/world.js"
