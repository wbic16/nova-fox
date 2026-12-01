#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD/EE==="
date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo; git ls-remote origin refs/heads/exo
git log --oneline -12
echo "tracked_dirty:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -30
echo "REBASE total:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
echo "branches:"; git branch -a | head -60; git ls-remote origin | grep -E "ee1579|ee1580|demo11" | head -20
echo "builds on HEAD:"; git ls-tree --name-only HEAD builds/ | sort -V | tail -20
echo "builds on disk:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -20
T=builds/demo114
echo "TREE=$T"; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs 2>/dev/null; ls "$T" | head -40
grep -o "NF_SHIP_EE:[0-9]*" "$T/index.html" | sort | uniq -c; sha256sum "$T/index.html"; wc -c "$T/index.html"
echo "===MONSTER_ACCEL==="
grep -n "MONSTER_ACCEL" "$T/world.js"
echo "===FIGHT TABLES grep==="
grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE_TICKS" "$T/world.js" | head -20
echo "===REALM_GEN / REALMS / PALETTES grep==="
grep -n "REALM_GEN\|REALM_PALETTES\|const REALMS\|PORTAL_ORDER" "$T/world.js" "$T/game3.js" | head -40
