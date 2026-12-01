#!/bin/bash
set -u
WT=~/nf-ship-ee1768; G=$WT/builds/demo174/game3.js; T=$WT/builds/demo174/test3.mjs
echo "=== all monsterHurt/strikeHit/strikeKill/monsterMorph call sites ==="
grep -n "monsterHurt(\|strikeHit()\|strikeKill()\|monsterMorph(" $G | grep -v "^\s*[0-9]*:  [a-z]"
echo "=== tone/noise return? ==="; sed -n '251,262p;288,324p' $G | nl -ba -v251
echo "=== does any sfx method return bool? ==="; grep -n "return true\|return false" $G | sed -n '1,40p'
echo "=== writer-pin precedents in test: includes assignment patterns ==="
grep -n "includes(\"[^\"]*=[^=\"]*\")\|includes('[^']*=[^=']*')" $T | head -n 60
echo "=== captainRoarAt pin precedent ==="; grep -n "captainRoarAt\|monsterHitAt" $T | head -n 40
echo "=== syncPrince dispatch context 6675,6690 ==="; sed -n '6675,6690p' $G | nl -ba -v6675
echo "=== REBASE in nf-repo top md via git grep at HEAD worktree? ==="
cd ~/nf-repo; grep -c REBASE-NEEDED *.md 2>/dev/null | grep -v ":0$" || echo "all zero"
echo "=== demo175 anywhere hub home (builds dirs only) ==="; ls -d ~/nf-*/builds/demo175 2>/dev/null || echo "none in nf-*/builds"; ls -d ~/nova-fox*/builds/demo175 2>/dev/null || echo "none nova-fox*"
