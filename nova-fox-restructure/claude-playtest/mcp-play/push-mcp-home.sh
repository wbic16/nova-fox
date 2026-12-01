#!/usr/bin/env bash
# Land ~/nova-fox-mcp (hub) in github.com/wbic16/nova-fox-mcp, EE 1648.
# Mint commit 8be78dc ("Initial commit", LICENSE only) is preserved as
# tag mint-initial on the remote BEFORE our exo history replaces it,
# push leased to the mint sha. Mirrors the EE 1636-1637 ion cannon.
set -eu
cd ~/nova-fox-mcp
MINT=8be78dc23d14c83cefdd84760d4a67d44262fe94
echo "== local state =="
git status --porcelain | head -5
git log --oneline exo | head -5
git remote -v | head -2
echo "local exo head: $(git rev-parse exo)"
echo "== fetch =="
git fetch origin
echo "origin/exo: $(git rev-parse origin/exo)"
[ "$(git rev-parse origin/exo)" = "$MINT" ] || { echo "MINT MISMATCH — aborting"; exit 1; }
echo "== preserve mint as tag =="
if git ls-remote --tags origin mint-initial | grep -q mint-initial; then
  echo "mint-initial already on remote"
else
  git tag -f mint-initial "$MINT"
  git push origin refs/tags/mint-initial
fi
echo "== push exo (leased to mint) =="
git push --force-with-lease="refs/heads/exo:$MINT" origin exo
echo "== readback =="
git ls-remote origin refs/heads/exo refs/tags/mint-initial
