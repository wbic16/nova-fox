#!/bin/bash
set -ex
cd ~/nf-build-ee1797
git add builds/demo179
git status --porcelain | head -5
git commit -m "demo179: THE SMALL ONE — new kind smallone (F-GAME-90 §4 item 4, EE 1797 producer build)

New kind authored per EE 1795-1796 design: hp 2, stages [5,15]
Huddled/Startled/Scattered, actions [lunge, spit, guard] base 5,
MONSTER_ACCEL 2.0, role = kind-name fallback (never hunter/stalker —
no sight aggro; enters a fight only when struck), carriable,
cap-counted, smallOneRises 1-in-4 in Nova Prime after bouncerRises
(effective 3/20). Mesh-only flinch: full-body startle across the
120 ms swing window, keyed to swing start (route (a)); voice-shaped
noise exactly once per flinch, Map-gated (syncSmallOne). Body scale
0.6, ears +25% and still. Scar-only; home scar names the Small One —
the book remembers. Unit 2621/0 hub-side. Producer tree — not
stamped, not staged." 2>&1 | tail -3
git rev-parse HEAD
git push origin ee1797-smallone 2>&1 | tail -3
git ls-remote origin ee1797-smallone exo
