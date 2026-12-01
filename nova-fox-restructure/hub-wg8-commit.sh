#!/bin/bash
set -u
cd ~/nf-wg8 || exit 1
cp /tmp/hub-wg8-verify.mjs builds/demo72/wg8-verify.mjs
cd builds/demo72 && node wg8-verify.mjs; echo "verify_exit=$?"; rm -f wg8-verify.mjs; cd ~/nf-wg8
echo "=== status ==="; git status --short
echo "=== full diff stat vs base ==="; git diff --stat 88d9e9cd7478dcd3885f00f9b10d4a583cafd072
echo "=== demo69/70/71 diff lines ==="; git diff 88d9e9cd7478dcd3885f00f9b10d4a583cafd072 -- builds/demo69 builds/demo70 builds/demo71 | wc -l
echo "=== numstat ==="; git diff --numstat 88d9e9cd7478dcd3885f00f9b10d4a583cafd072
git add builds/demo72/world.js builds/demo72/test3.mjs
git -c user.name="Penelope (wg8 producer)" -c user.email="penelope@mirrorborn" commit -m "wg8-terrain: coordinate-keyed terrain layer + fingerprint (F-GAME-8, demo72)

heightAt = baseHeightAt (historical formula, renamed) + deltaH, where
deltaH = round(ampDelta * (2*vnoise(coordSeed,x,z,cellDelta)-1)) from
c = realmCoord(id); ampDelta=(c0+c1+c2)%3, cellDelta=22+4*((c6+c7+c8)%4).
Exclusions (deltaH=0): Arrival pad +-3 all realms, Deep Stone barrow
footprint+2, ITEM_SPOTS +-1; tunnel/transit anchoring reads layered
heightAt by construction (see world.js comment). genChunk dressing:
boulder gate 0.42+0.02*((c5%5)-2), grove cell 20+(c3%5). Exported:
terrainAmpDelta/terrainCellDelta/deltaH/baseHeightAt/terrainFingerprint
([320,384) grid: mode/min/max/mean/distinct/ampDelta/cellDelta).
Unit: 1087 passed / 0 failed hub-side (1081 wg7 baseline + 6 wg8 tests;
wg8 tests + heightAt re-pins already present in test3.mjs at wg7 base)."
echo "commit_exit=$?"
git log --oneline -2; git rev-parse HEAD; git status --short
