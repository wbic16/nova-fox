#!/bin/bash
set -e
cd /home/wbic16/nf-d1-ee1586/builds/demo115
python3 build3.py 2>&1 | tail -6
echo "--- built index checks ---"
grep -o 'NF_SHIP_EE:[0-9]*' index.html
grep -c 'id="scoreline" class="opt"' index.html || echo "scoreline opt: 0 (good)"
grep -c 'id="questline" class="opt"' index.html || echo "questline opt: 0 (good)"
grep -c 'scoreFloaterText' index.html
grep -o '<div id="scoreline">[^<]*' index.html
grep -o '<div id="questline">[^<]*' index.html | head -c 120; echo
echo "--- index diff vs demo114 index (stat) ---"
diff /home/wbic16/nf-repo/builds/demo114/index.html index.html | grep -c '^[<>]' || true
diff /home/wbic16/nf-repo/builds/demo114/_built_module3.mjs _built_module3.mjs | grep -c '^[<>]' || true
echo "--- unit re-run ---"
node test3.mjs 2>&1 | tail -2
echo "--- git status (worktree) ---"
cd /home/wbic16/nf-d1-ee1586
git status --porcelain | head -n 20
git status --porcelain | wc -l
