#!/bin/bash
set -ex
cd ~/nf-build-ee1783
git add builds/demo177
git status --porcelain | head -5
git commit -m "demo177: THE BOUNCER — new kind bouncer (F-GAME-90 §4 item 4, EE 1783 producer build)

New kind authored per EE 1782 design: hp 2, stages [6,18] Crouched/Sprung/Loose,
actions [lunge, spit, guard] base 5, hunter/solitary/carriable/cap-counted,
bouncerRises 1-in-4 in Nova Prime after flickerRises. Mesh-only bounce:
47-frame cycle, 350 ms apex hang, no landing compression, stripe spacing
x1.02/bounce, spring sfx 180 ms before landing (syncBouncer). Scar-only.
Unit 2572/0 hub-side. Producer tree — not stamped, not staged." 2>&1 | tail -3
git rev-parse HEAD
git push origin ee1783-bouncer 2>&1 | tail -3
git ls-remote origin ee1783-bouncer exo
