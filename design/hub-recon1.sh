#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
echo '=== git show 8f8625e (demo23 commit) ==='
git show --stat 8f8625e | head -40
echo '=== demo23 tree top ==='
ls builds/demo23/ | head -40
echo '=== demo23 index hash ==='
sha256sum builds/demo23/index.html 2>/dev/null
echo '=== demo23 ideaCoord ==='
grep -o 'ideaCoord[^,]*' builds/demo23/game3.js | head -3
grep -c '1.1.1/1.1.7/1.1.1' builds/demo23/game3.js
echo '=== demo22 mtimes (newest 8) ==='
ls -lt builds/demo22/ | head -10
echo '=== demo22 index hash ==='
sha256sum builds/demo22/index.html 2>/dev/null
echo '=== narration e2e logs anywhere recent ==='
ls -lt /home/wbic16/nf-ship/ 2>/dev/null | head
find /home/wbic16 -maxdepth 2 -name '*narr*' -newermt '2026-11-26 17:50' 2>/dev/null | head
echo '=== running chrome/node/playwright ==='
ps aux | grep -E 'chrom|node|playwright' | grep -v grep | head -10
echo '=== demo21 status ==='
git status --porcelain builds/demo21 | head
echo '=== unit runner present in demo23/demo22? ==='
ls builds/demo23/test3.mjs builds/demo22/test3.mjs builds/demo23/cdp_test3.mjs builds/demo22/cdp_test3.mjs 2>&1
