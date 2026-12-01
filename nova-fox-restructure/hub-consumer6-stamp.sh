#!/bin/bash
set -eu
cd /home/wbic16/nf-consumer-item6
echo "=== PRE ==="; date -Is; git status --porcelain=v1 -b | head -10; echo "HEAD=$(git rev-parse HEAD)"
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )); echo "SHIP_EE=$EE"; echo "$EE" > /tmp/demo68-ship-ee.txt
cd builds/demo68
echo "=== STAMP game3.js ==="
grep -n 'NF_SHIP_EE:' game3.js | head -3
sed -i "s/NF_SHIP_EE:1198/NF_SHIP_EE:$EE/" game3.js
grep -n 'NF_SHIP_EE:' game3.js | head -3
echo "token_count_source=$(grep -o "NF_SHIP_EE:$EE" game3.js | wc -l)"
echo "=== REBUILD ==="
python3 build3.py --lite > /tmp/demo68-build-stamp.log 2>&1; echo "build_exit=$?"
grep -E "narration|intro film|lite:|assets/" /tmp/demo68-build-stamp.log | head -10
python3 - <<'PY'
data=open('index.html','rb').read()
print("index_len=",len(data)); print("intro_film_embedded=", b'phext-intro' in data or len(data)>7000000)
PY
grep -E "beats embedded|NOT FOUND" /tmp/demo68-build-stamp.log || true
echo "=== UNIT POST-STAMP ==="
node test3.mjs > /tmp/demo68-unit-stamp.log 2>&1; echo "unit_exit=$?"; tail -2 /tmp/demo68-unit-stamp.log
echo "=== ARTIFACTS ==="
ls -d assets/$EE; find assets/$EE -type f | wc -l
for f in index.html lite.html; do sha256sum "$f"; stat -c '%s %n' "$f"; echo "$f token_$(grep -o "NF_SHIP_EE:$EE" "$f" | wc -l) oldtoken_$(grep -o 'NF_SHIP_EE:1198' "$f" | wc -l)"; done
sha256sum assets/$EE/nova-fox.phext.gz 2>/dev/null; stat -c '%s %n' assets/$EE/nova-fox.phext.gz 2>/dev/null
echo "=== COMMIT + PUSH ==="
cd /home/wbic16/nf-consumer-item6
git add builds/demo68
git status --porcelain=v1 | head -5; echo "staged_files=$(git diff --cached --name-only | wc -l)"
git commit -m "demo68: consumer — Item #6 THE CINDER HUSK delta (world.js/game3.js/test3.mjs from demo67/91d4435) landed on demo66 lineage, stamped NF_SHIP_EE:$EE" > /tmp/demo68-commit.log 2>&1; echo "commit_exit=$?"; tail -2 /tmp/demo68-commit.log
echo "NEW_HEAD=$(git rev-parse HEAD)"
git push origin HEAD:exo > /tmp/demo68-push.log 2>&1; echo "push_exit=$?"; cat /tmp/demo68-push.log
git ls-remote origin exo
echo "EE_END=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
