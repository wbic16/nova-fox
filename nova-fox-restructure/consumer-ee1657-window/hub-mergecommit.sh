#!/bin/bash
set +e
echo "=== CONSUMER EE1657 LAND COMMIT (local only, push after gates) ==="
cd ~/nf-consumer-ee1657 || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo154 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo154=$(git diff --cached --name-only | grep -vc '^builds/demo154/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo154: consumer EE1657 land ExoSand micro-opt+grains (demo142@c443d5c->demo149@2a26ded) + atmosphere stack lighting/water/wind (demo148@50a1987->demo150@cab135c->demo151@8b9b35e->demo152@9b5bbc0) + historic variants (demo148@50a1987->demo150@35a8677, renumbered to demo154) onto exo 23ff4ba; base tree demo153@23ff4ba (demo154 next free); per-file three-way merge-file, test3.mjs EOF-append anchor hunks resolved by construction (both pin blocks byte-verbatim, EE1645 precedent)" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "status_after=$(git status --porcelain | wc -l)"
echo "=== LAND COMMIT DONE (NOT pushed - gates decide) ==="
