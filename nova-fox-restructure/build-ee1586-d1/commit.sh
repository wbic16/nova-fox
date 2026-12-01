#!/bin/bash
set -e
cd /home/wbic16/nf-d1-ee1586
git add builds/demo115
git commit -m "demo115: producer build EE1586 - dopamine loop D1 (F-GAME-88): scoreline+questline leave the extras gate; score rise floats +N at the score line via coinFloater in syncHud; 12 D1 pins, unit 1992/0"
git log --oneline -2
git rev-parse HEAD
git push origin ee1586-dopamine-d1 2>&1 | tail -3
git ls-remote origin ee1586-dopamine-d1
echo "--- exo untouched ---"
git ls-remote origin exo
git status --porcelain | head
