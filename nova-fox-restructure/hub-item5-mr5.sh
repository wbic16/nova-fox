#!/bin/bash
set -u
cd /tmp/item5-wt || exit 9
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "EE_NOW=$EE"
git add builds/demo43/cdp_test3.mjs builds/demo43/world.js builds/demo43/game3.js builds/demo43/test3.mjs builds/demo43/_built_module3.mjs builds/demo43/index.html
echo "=== STAGED ==="; git diff --cached --stat
git commit -m "demo43: Item #5 MERGE-READY EE $EE — loop lineage e2e harness fixes ported onto demo41 lineage (EE 1107 walkUntilRealm in-transit steering; EE 1113 crossInstrumented/walkVeer/crossToRealm fixes; EE 1118 tunnelServes both-ends game fix; EE 1122 menu-gate + fox-vision harness fixes). Rebased onto stack head 762ca44 (all Build 42 MRs P-1..P-6, S-1, S-2, S-2b, S-3 ancestors; demo43 unchanged on head so delta applies byte-identical). Gates: unit 580/0; Jenkins nova-fox-e2e-demo27 #35 SUCCESS 261/0 at EE 1125, zero new failure names. Producer merge-ready only — no NF_SHIP_EE stamp, no staging."
echo "commit_exit=$?"
git rev-parse HEAD
echo "=== FETCH + PUSH ==="
cd ~/nf-repo && git fetch origin exo 2>&1
echo "origin_before_push=$(git rev-parse origin/exo)"
cd /tmp/item5-wt
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
cd ~/nf-repo && git fetch origin exo 2>&1; echo "origin_after_push=$(git rev-parse origin/exo)"
git ls-remote origin exo
# cleanup temp worktree
cd ~/nf-repo && git worktree remove --force /tmp/item5-wt; echo "wt_remove_exit=$?"
git worktree list
echo "=== SHARED WORKTREE FINAL STATE ==="
git rev-parse HEAD; git status --porcelain
