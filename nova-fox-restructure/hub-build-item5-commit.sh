#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "7d2ec4ae16cff8d6752efd51c0360ce542630a20" ] || { echo "HEAD MOVED — STOP"; exit 3; }
git status --porcelain | head -20
git add builds/demo43
echo "staged files: $(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo43/' && echo "NON-DEMO43 STAGED — STOP" && exit 4 || true
git -c user.name="Emise (builder)" -c user.email="emise@phext.io" commit -m "demo43: Item #5 — port loop-lineage e2e harness fixes (demo36) onto demo42 gate lineage, harness only (cdp_test3.mjs, port 9463, 261 checks)" > /tmp/demo43-commit.log 2>&1; echo "commit_exit=$?"
tail -3 /tmp/demo43-commit.log
echo "NEW_HEAD=$(git rev-parse HEAD)"
git push origin exo 2>&1 | tail -5
git fetch origin exo; echo "origin_after=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] && echo "PUSH_VERIFIED: yes" || echo "PUSH_VERIFIED: NO"
git status --porcelain | head -20
echo "=== DONE COMMIT ==="
