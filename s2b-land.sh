#!/bin/bash
# s2b-land.sh — land builds/demo50 from a temp worktree on the hub.
# Fetch-first, fast-forward only, never force; ls-remote verified.
set -eu
REPO=~/nf-repo
WT=~/s2b-wt
A=~/nf-env/areas/s2bgate/engine/integration
cd "$REPO"
git fetch origin exo
HEAD_REMOTE=$(git rev-parse origin/exo)
echo "origin/exo: $HEAD_REMOTE"
[ "$HEAD_REMOTE" = "5d278f560ac8ab00917117f6506ce03cd1d06bd7" ] || {
  echo "ABORT: exo moved since seeding — rebase review needed"; exit 5; }
git worktree remove --force "$WT" 2>/dev/null || rm -rf "$WT"
git worktree add "$WT" origin/exo > /dev/null 2>&1
cd "$WT"
cp -r builds/demo49 builds/demo50
for f in game3.js test3.mjs cdp_test3.mjs probe-s2b.mjs index.html lite.html _built_module3.mjs; do
  cp "$A/$f" "builds/demo50/$f"
done
echo "== delta vs demo49 (must be exactly the 7 files) =="
diff -rq builds/demo49 builds/demo50 || true
git add builds/demo50
echo "== staged files =="
git status --porcelain | head -12
git -c user.name="Emise Mirrorborn" -c user.email="emise@phext.io" commit -q -F ~/s2b-commit-msg.txt
NEW=$(git rev-parse HEAD)
echo "committed: $NEW"
git push origin HEAD:exo
echo "== ls-remote verify =="
git ls-remote origin exo
git worktree remove --force "$WT" || true
echo "LANDED $NEW"
