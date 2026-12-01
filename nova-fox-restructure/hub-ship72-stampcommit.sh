#!/bin/bash
set +e
cd ~/nf-gfix || exit 1
SHIP_EE=$(cat /tmp/ship72-ship-ee.txt)
echo "SHIP_EE=$SHIP_EE HEAD_before=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before=$(git rev-parse origin/exo)"
if [ "$(git rev-parse origin/exo)" != "997ab038ccbbbabc3cbd422613dffa1fd2f1f75d" ]; then echo "STOP_EXO_MOVED"; exit 3; fi
# staging-mapping evidence (pre-commit, built tree)
cd builds/demo72 || exit 1
echo "=== COVER / ASSET HASHES ==="
find . -maxdepth 2 -name "cover.jpg" -exec sha256sum {} \; -exec stat -c "%s %n" {} \;
sha256sum assets/$SHIP_EE/nova-fox.phext assets/$SHIP_EE/nova-fox.phext.gz assets/$SHIP_EE/manifest.json 2>/dev/null
stat -c "%s %n" assets/$SHIP_EE/nova-fox.phext assets/$SHIP_EE/nova-fox.phext.gz assets/$SHIP_EE/manifest.json 2>/dev/null
cd ~/nf-gfix || exit 1
git add builds/demo72 2>&1
git status --porcelain | head -60
echo "staged_count=$(git diff --cached --name-only | wc -l)"
git diff --cached --stat | tail -5
git commit -m "demo72: stamp NF_SHIP_EE:$SHIP_EE" 2>&1 | tail -3
echo "stamp_commit=$(git rev-parse HEAD)"
git show --stat HEAD | head -60
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
git ls-remote origin exo
git log --format='%H %s' -5 HEAD
echo "=== DONE STAMPCOMMIT SHIP72 ==="
