#!/bin/bash
set +e
echo "=== PRODUCER REBASE EE1373 FLICKER COMMIT START ==="
cd ~/nf-flicker || exit 1
echo "head_before=$(git rev-parse HEAD)"
git status --porcelain | head -20
echo "changed_files=$(git status --porcelain | wc -l)"
echo "--- resolved hunk 1 (rise kind + placeOk) ---"
grep -n -A6 'const riseKind' builds/demo74/world.js | head -10
echo "--- resolved hunk 2 (engage condition) ---"
grep -n -B8 'm.kind === "flicker") && !m.engaged' builds/demo74/world.js | head -14
echo "--- footprint of regenerated artifacts vs tuned demo73 ---"
for f in _built_module3.mjs index.html lite.html; do
  a=$(diff builds/demo73/$f builds/demo74/$f 2>/dev/null | grep -c '^>'); d=$(diff builds/demo73/$f builds/demo74/$f 2>/dev/null | grep -c '^<'); echo "$f +$a/-$d (tuned73->rebased74)"
done
diff -rq builds/demo73 builds/demo74 | head -12
git add builds/demo74; echo "add_exit=$?"
git commit -m "demo74: THE FLICKER rebased onto tuned demo73 (exo b6550d4) — REBASE-NEEDED answered (EE 1373): world.js 3 hunks composed (rise ternary + placeOk guard; engage kind list + heldOff/guardOn; transit block under PURSUIT_CAP), tx/ty composition for the heading aim; unit 1350/0" > /tmp/nf1373/commit.log 2>&1; echo "commit_exit=$?"
cat /tmp/nf1373/commit.log
echo "new_head=$(git rev-parse HEAD)"
echo "new_parent=$(git rev-parse HEAD^)"
echo "dirty_after=$(git status --porcelain | wc -l)"
git show --stat HEAD | head -25
echo "=== COMMIT DONE ==="
