#!/bin/bash
# Restore builds/demo51 to P-5's exact tree (9543acb) after the
# P-2 fix landing (14d1ce1) overwrote 7 of its files. Path-scoped
# to builds/demo51 only. Push is fast-forward only, never force.
set -eu
REPO="/home/wbic16/nf-repo"
WT="/home/wbic16/p2fix-restore-wt"
P5="9543acb837f00f20fcda7d679cca5fe4ae1c652a"

git -C "$REPO" fetch origin
HEAD=$(git -C "$REPO" rev-parse origin/exo)
echo "origin/exo: $HEAD"
rm -rf "$WT"
git -C "$REPO" worktree add --detach "$WT" origin/exo >/dev/null
# Restore every file of P-5's demo51 over the overwritten tree.
git -C "$WT" checkout "$P5" -- builds/demo51
# Remove any file under builds/demo51 that P-5's tree does not have.
git -C "$REPO" ls-tree -r --name-only "$P5" builds/demo51 | sort > /tmp/p5-demo51-files.txt
(cd "$WT" && find builds/demo51 -type f | sort) > /tmp/now-demo51-files.txt
comm -13 /tmp/p5-demo51-files.txt /tmp/now-demo51-files.txt | while read -r f; do
  echo "removing stray: $f"
  rm "$WT/$f"
  git -C "$WT" add -A "builds/demo51" >/dev/null 2>&1 || true
done
git -C "$WT" add -A builds/demo51
# Verify byte-identical to P-5's tree before committing.
if [ -n "$(git -C "$WT" diff --cached "$P5" -- builds/demo51)" ]; then
  echo "ABORT: restored demo51 still differs from P-5's tree" >&2
  git -C "$WT" diff --cached "$P5" --stat -- builds/demo51 >&2
  exit 5
fi
echo "demo51 verified identical to $P5"
git -C "$WT" -c user.name="Emise" -c user.email="emise@phext.io" commit -q -F /home/wbic16/p2fix-restore-msg.txt
NEW=$(git -C "$WT" rev-parse HEAD)
echo "committed: $NEW"
git -C "$REPO" fetch origin
if [ "$(git -C "$REPO" rev-parse origin/exo)" != "$HEAD" ]; then
  echo "ABORT: origin/exo moved during restore ($HEAD -> $(git -C "$REPO" rev-parse origin/exo))" >&2
  exit 4
fi
git -C "$WT" push origin HEAD:exo
git -C "$REPO" fetch origin
echo "origin/exo now: $(git -C "$REPO" rev-parse origin/exo)"
git -C "$REPO" worktree remove --force "$WT"
echo "RESTORED demo51 (P-5) at $NEW"
