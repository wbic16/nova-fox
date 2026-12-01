#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== diff demo91 vs demo92 ==="
diff -rq builds/demo91 builds/demo92 | head -30
echo "=== per-file diffstat ==="
for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs; do echo "$f: $(diff builds/demo91/$f builds/demo92/$f 2>/dev/null | grep -c '^[<>]') changed lines"; done
diff -rq builds/demo91 builds/demo92 | wc -l
git add builds/demo92
echo "staged_files=$(git diff --cached --name-only | wc -l)"
echo "outside_demo92=$(git diff --cached --name-only | grep -vc '^builds/demo92/')"
git diff --cached --stat | tail -5
git -c user.name="nova-fox producer" -c user.email="producer@nova-fox.local" commit -m "demo92: THE STRATUM (monster stream) — build, unit 1644/0" -m "New native monster kind stratum, native to Trust Fall only (EE 1461 design): stratumRises 1-in-4 scroll hash beside husk/flicker/bracehold/undercut in world.js, hp 3, always stalker, stages [8,20] Layered/Faulted/Sheer, actions [guard,lunge,spit] base 6 spit range 11, solitary (no pack strike-share, no pack memory either direction), shared guard glance, snare at standard factor, no MONSTER_ACCEL entry, realm-cap counted, carriable, scar names Trust Fall, visible phase 0. game3.js intro/mesh (layered bands, no PointLight)/hurt/morph per undercut/bracehold precedents; test3.mjs per-kind section pins all of it (37 stratum checks). Built hub-side via build3.py --lite, narration 35 beats embedded; NF_SHIP_EE:1458 unchanged (producer tree, unstamped)."
echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -2
git push origin exo 2>&1 | tail -3
echo "push_exit=$?"
echo "ls_remote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
sha256sum builds/demo92/index.html; ls -l builds/demo92/index.html
