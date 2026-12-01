#!/bin/bash
set -u
echo "== ls-remote =="
git -C ~/nf-ship-ee1717 ls-remote origin exo 2>&1
git -C ~/nf-ship-ee1717 rev-parse HEAD; git -C ~/nf-ship-ee1717 branch --show-current
git -C ~/nf-repo rev-parse HEAD 2>&1
echo "== REBASE-NEEDED all clones =="
for d in ~/nf-repo ~/nf-ship-ee1717 ~/nf-consumer-ee1715; do echo "-- $d"; grep -l "REBASE-NEEDED" $d/*.md 2>/dev/null || echo none; done
ls ~/nf-ship-ee1717/copy-tree.sh 2>&1; cat ~/nf-ship-ee1717/copy-tree.sh 2>&1 | head -n 60
echo "== demo165 free =="
ls -d ~/nf*/builds/demo165 2>/dev/null || echo "no demo165"
find ~ -maxdepth 4 -name demo165 2>/dev/null | head
ls -d ~/nf-build-ee1721 2>/dev/null && echo WT_EXISTS || echo WT_free
echo "== demo164 hashes =="
cd ~/nf-ship-ee1717/builds/demo164 && sha256sum index.html lite.html game3.js world.js test3.mjs build3.py page3.html _built_module3.mjs 2>&1; ls -la | head -n 40
grep -o "NF_SHIP_EE:[0-9]*" index.html lite.html game3.js | sort | uniq -c
