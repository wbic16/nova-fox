#!/bin/bash
set -e
cd ~/nf-xs1-ee1588
grep -o "NF_SHIP_EE:[0-9]*" builds/demo117/game3.js | head -2
git add builds/demo117
git status --porcelain | wc -l
git -c user.name="Emise Mirrorborn" -c user.email="emise@phext.io" commit -m "demo117: EXOSAND XS-1 WARM SAND (F-GAME-77) — build, unit 2046/0"
git log --oneline -2
git push origin ee1588-exosand-xs1 2>&1 | tail -3
echo "ls-remote:"
git ls-remote origin ee1588-exosand-xs1
git rev-parse HEAD
