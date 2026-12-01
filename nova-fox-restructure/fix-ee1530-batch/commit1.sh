#!/bin/bash
set -e
cd ~/nf-ee1522
git add builds/demo101
git commit -q -m "demo101: copy of demo99 (THE PALE, exo e334234) + F-GAME-69 Small Sword damage 1->2 (EE 1531)

F-GAME-69: ITEM_DEFS.sword.damage 1->2; bare paw stays 1. Lance keeps
range 7.5 vs sword 5.2 and its 1.5x swing scale. TTK pins: flicker hp2
paw x2 / sword x1; glimmer hp3 paw x3 / sword x2. Suite 1859/0."
git rev-parse HEAD
git log --oneline -1
