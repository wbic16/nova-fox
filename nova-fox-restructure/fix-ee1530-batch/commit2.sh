#!/bin/bash
set -e
cd ~/nf-ee1522
git add builds/demo101
git commit -q -m "F-GAME-71: breakthrough popup capped at 2 per game session (EE 1531)

world.js: BREAKTHROUGH_POPUP_CAP=2 + breakthroughPopupAllowed (pure).
game3.js: module-level breakthroughPopupsShown (module load = session,
the collectBeaten idiom; never persisted) gates only the shaping
'broken through — for good' damagePopup. Break/yield/noise unchanged;
chisel copy at the single-block path untouched. Suite 1863/0."
git rev-parse HEAD
