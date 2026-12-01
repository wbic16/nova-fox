#!/bin/bash
set -e
cd ~/nf-fgame45-ee1611
echo "=== footprint demo126 vs demo129"
diff -rq builds/demo126 builds/demo129 || true
echo "=== stamp count demo129"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo129/index.html | sort | uniq -c
git add builds/demo129
git status --short | head -5
git commit -m "demo129: F-GAME-45 fix EE1611 - the board always shows Your account (name, \$N, arrival EE, home) read back from the identity record; free players see the honest free-tier state - unit 2126/0" 2>&1 | tail -2
git push origin ee1611-fgame45-account 2>&1 | tail -3
echo "LOCAL $(git rev-parse HEAD)"
echo "REMOTE $(git ls-remote origin ee1611-fgame45-account)"
