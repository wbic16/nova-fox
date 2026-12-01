#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; echo "unix_now=$(date +%s)"
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== FETCH ==="
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "origin/exo=$(git rev-parse origin/exo)"
git log --oneline -6
echo "=== STATUS ==="; git status --porcelain | head -40; echo "(end status)"
echo "=== BUILDS ==="; ls -d builds/demo* 2>/dev/null | sort -V; echo "(end builds)"
echo "=== MR COMMITS ==="
echo "demo38_base=474eb246f5990f0b27cb3345cb1d8e19ce46c356"
echo "demo39_feat=33426b309d5df702b2db3170cbf9489c6425aa4e"
git log --oneline 474eb246f5990f0b27cb3345cb1d8e19ce46c356..33426b309d5df702b2db3170cbf9489c6425aa4e 2>&1 | head -20
echo "--- diffstat 38..39 ---"
git diff --stat 474eb246f5990f0b27cb3345cb1d8e19ce46c356 33426b309d5df702b2db3170cbf9489c6425aa4e 2>&1 | head -40
echo "--- name-only 38..39 ---"
git diff --name-only 474eb246f5990f0b27cb3345cb1d8e19ce46c356 33426b309d5df702b2db3170cbf9489c6425aa4e 2>&1
echo "=== DEMO40 TREE ==="
ls -la builds/demo40/ 2>&1 | head -60
echo "--- demo40 files sizes ---"
ls -l builds/demo40/index.html builds/demo40/game3.js builds/demo40/ideas.js builds/demo40/page3.html builds/demo40/test3.mjs builds/demo40/cdp_test3.mjs 2>&1
echo "--- demo40 index tokens ---"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo40/index.html 2>/dev/null | sort | uniq -c
sha256sum builds/demo40/index.html 2>/dev/null; stat -c '%s' builds/demo40/index.html 2>/dev/null
echo "--- demo40 coords ---"
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo40/game3.js 2>/dev/null | head -20
grep -c '1.1.1/1.1.2/1.1.1' builds/demo40/game3.js 2>/dev/null; echo "board grep above"
grep -n 'roadmapSplit\|renderRoadmap\|board-roadmap\|The road ahead\|ROADMAP_' builds/demo40/game3.js builds/demo40/ideas.js builds/demo40/page3.html 2>/dev/null | head -20; echo "(end roadmap in demo40 - empty means absent)"
echo "--- demo40 idea door presence ---"
grep -c 'ideaCoord' builds/demo40/game3.js 2>/dev/null
grep -n 'idea' builds/demo40/game3.js 2>/dev/null | head -30
ls builds/demo40/*.js builds/demo40/*.html builds/demo40/*.py builds/demo40/*.mjs 2>/dev/null
echo "--- demo40 build scripts / reports ---"
ls builds/demo40/*.md builds/demo40/*.txt builds/demo40/*.sh 2>/dev/null; ls *.md reports/*.md 2>/dev/null | head -20
grep -rn 'demo40' --include='*.md' . 2>/dev/null | grep -v builds/demo | head -30
echo "=== DEMO39 vs DEMO40 source comparison ==="
for f in ideas.js game3.js page3.html test3.mjs cdp_test3.mjs; do
  echo "--- $f ---"
  ls -l builds/demo38/$f builds/demo39/$f builds/demo40/$f 2>&1
  echo "sha38:"; sha256sum builds/demo38/$f 2>/dev/null
  echo "sha39:"; sha256sum builds/demo39/$f 2>/dev/null
  echo "sha40:"; sha256sum builds/demo40/$f 2>/dev/null
done
echo "=== DIFF SIZES ==="
for f in ideas.js game3.js page3.html test3.mjs cdp_test3.mjs; do
  echo "--- diff 38->39 $f lines ---"; git diff 474eb246f5990f0b27cb3345cb1d8e19ce46c356 33426b309d5df702b2db3170cbf9489c6425aa4e -- builds/demo39/$f 2>/dev/null | wc -l
  echo "--- diff demo39file vs demo40file $f (worktree) ---"; diff builds/demo39/$f builds/demo40/$f 2>/dev/null | wc -l; echo "diff_exit_demo39_vs_40_$f=$?"
done
echo "=== DEMO40 game3 BACKEND ==="
grep -n 'BACKEND\|Coord' builds/demo40/game3.js 2>/dev/null | head -40
echo "=== DEMO38/39 BACKEND ==="
grep -n 'BACKEND\|Coord' builds/demo39/game3.js 2>/dev/null | head -40
echo "=== DEMO40 structure: assets? lite? ==="
ls builds/demo40/assets 2>/dev/null | head; find builds/demo40 -maxdepth 2 -type d | head -20
head -c 2000 builds/demo40/index.html 2>/dev/null; echo
echo "=== DONE RECON ==="
