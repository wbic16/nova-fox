#!/bin/bash
# Land MP-1's game tree as the next free builds/demoN on exo.
# Detached worktree at origin/exo; the area tree is copied whole
# (minus the boot diagnostic scratch); one commit; fetch-first,
# never force; ls-remote verifies the landing.
set -eu
REPO=/home/wbic16/nf-repo
AREA=/home/wbic16/nf-env/areas/mp1/builds/demo58
cd $REPO
git fetch origin exo
NEXT=$(git ls-tree --name-only origin/exo builds/ | grep -oE "demo[0-9]+$" | grep -oE "[0-9]+" | sort -n | tail -1)
NEXT=$((NEXT + 1))
echo "next free: demo$NEXT (exo head $(git rev-parse --short origin/exo))"
WT=/tmp/mp1-land-$$
git worktree add --detach $WT origin/exo
mkdir -p $WT/builds/demo$NEXT
cp -a $AREA/. $WT/builds/demo$NEXT/
rm -f $WT/builds/demo$NEXT/boot-diag.mjs
cd $WT
git add builds/demo$NEXT
git -c user.name="MP-1 producer" -c user.email="mp1@phext.tech" commit -m "demo$NEXT: MP-1 — multiplayer launch-day attempt: websocket presence (echolocation rooms), strength in numbers, the pulse heals, households (EE 1151/1153/1154/1157)

Seeded from demo58 (5ec580a). New: modules part mp.js (wire codec,
roster law, interpolation, togetherness + fraction-pool strike
bonus, pulse judge, household set), the gateway relay rides
mp_relay.py beside gateway.py (hub workspace, not this tree).
Esc-menu Multiplayer toggle, pulse action (Equal, remappable),
remote fox meshes, together HUD chip, pulse ring + healer floater.
Gates at landing: unit 847/0, relay pins 29/29, two-client probe
32/0 (probe-mp.mjs in this tree; Jenkins nova-fox-e2e-mp1).
BUILD-42 MP-1 CONDITIONAL: composes only if the stamp has not
happened — the coordinator decides."
git push origin HEAD:exo
git ls-remote origin exo
git worktree remove --force $WT
echo "LANDED demo$NEXT"
