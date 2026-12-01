#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
date -u; date; python3 -c "import time; print('EE', int((time.time()-1795327200)//420)+1)"
git fetch origin exo; echo "fetch_exit=$?"
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git rev-parse origin/exo
git ls-remote origin exo
git log --oneline -6
echo "tracked_dirty:"; git status --porcelain --untracked-files=no | wc -l; git status --porcelain | head -20
echo "builds:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -8
echo "demo98 exists?"; ls -ld builds/demo98 2>&1
echo "demo99 exists?"; ls -ld builds/demo99 2>&1
echo "REBASE-NEEDED:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print "total",s}'
T=builds/demo98
echo "TREE=$T"; ls "$T" | head -40; wc -l "$T"/world.js "$T"/game3.js "$T"/test3.mjs
grep -o "NF_SHIP_EE:[0-9]*" "$T/index.html" | sort | uniq -c
sha256sum "$T/index.html"; ls -l "$T/index.html"
echo "===TABLES==="
sed -n '385,400p' "$T/world.js"
sed -n '505,560p' "$T/world.js"
echo "===REALMS==="
sed -n '80,135p' "$T/world.js"
grep -n "PORTAL_ORDER" "$T/world.js" "$T/game3.js" | head
grep -n -A 14 "PORTAL_ORDER" "$T/game3.js" | head -30
echo "===REALM_GEN==="
sed -n '895,975p' "$T/world.js"
