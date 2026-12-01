#!/bin/bash
cd ~/nf-item6 || exit 1
echo "--- status (must show only builds/demo67) ---"; git status --porcelain | head -10
echo "--- demo66 untouched check ---"; git status --porcelain builds/demo66 | wc -l; sha256sum builds/demo66/index.html
git add builds/demo67 && git -c user.name="nova-fox producer" -c user.email="producer@phext.local" commit -m "demo67: Item #6 BUILD — THE CINDER HUSK (monster stream)

New monster kind 'husk': Ashfall-only hashed 1-in-4 scroll rise,
hp 4 true strikes, half-step pace by nature, solitary (no pack
share either way), snare-deaf, carriable with nativeness kept,
scar-only death (abroad scar line names Ashfall), longer-glimpse
visibility, brick mesh scale 1.3 ember variant, own intro card.
Unit: 920 passed, 0 failed (895 baseline + 25 new husk checks).
Not staged, not stamped (NF_SHIP_EE:1198 stands), not pushed." 2>&1 | tail -3
git rev-parse HEAD; git log --oneline -2; git status --porcelain | head -5
echo "--- final artifacts ---"; stat -c '%s %n' builds/demo67/index.html builds/demo67/_built_module3.mjs; sha256sum builds/demo67/index.html
git diff --stat HEAD~1 HEAD -- builds/demo67/world.js builds/demo67/game3.js builds/demo67/test3.mjs | tail -4
