#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
for f in ideas.js economy.js forms.js _built_module3.mjs; do node --check "$f" && echo "check OK $f"; done
cd ~/nf-build-ee1747
git add builds/demo171
git status --porcelain | head -10
git -c user.name="Penny (Muse)" -c user.email="penny@phext.io" commit -m "demo171: F-GAME-114 — the guardian never enters the wall (EE 1747 BUILD)

Guardian passability learns the Hall's real geometry: the
_monsterPassable guardian branch keeps the DUNGEON bbox as outer
bound and additionally requires the whole body box
(GUARDIAN_BODY_HALF_BLOCKS = 0.8, from the shipped 1.7-scale mesh,
torso ~1.33x1.56 blocks) to clear every solid column it would
occupy — perimeter brick, the six pillar columns, the Deep Stone
pedestal, shaft spiral bricks — via baseBlockAt/isSolid at the
standing span. _monsterMove sweeps the guardian's displacement
(0.2-cell samples) with axis-projection fallback, so rush/recoil
speeds cannot tunnel pillars. Strictly additive for kind guardian;
no other kind's passability or motion changes. Heart gating
untouched.

19 new fgame114 pins in test3.mjs (phase hp 30/20/10 x stalk /
recoil / rush / settle-carry x pillars / pedestal / walls, plus
_monsterPassable refusal pins and an open-floor slam-reach
regression per phase): 16 FAIL on demo170 code, all pass here.
Full unit suite: 2505 passed, 0 failed. NF_SHIP_EE stays 1743 —
producer tree, not stamped, not staged." 2>&1 | tail -3
git rev-parse HEAD
git push origin ee1747-fgame114-guardian-wall 2>&1 | tail -3; echo "push_exit=$?"
git ls-remote origin ee1747-fgame114-guardian-wall exo
git status --porcelain | head -5
