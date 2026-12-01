#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== git branch -a ==="
git branch -a
echo "=== git ls-remote origin (all) ==="
git ls-remote origin
echo "=== git worktree list ==="
git worktree list
echo "=== ~/nf-* dirs ==="
ls -ld ~/nf-* 2>&1
for d in ~/nf-*; do echo "--- $d ---"; ls "$d" 2>&1 | head -20; if [ -e "$d/.git" ]; then git -C "$d" rev-parse --abbrev-ref HEAD 2>&1; git -C "$d" rev-parse HEAD 2>&1; git -C "$d" status --porcelain --untracked-files=no 2>&1 | head -20; fi; done
echo "=== MR-ENTRY.md / BUILD-QUEUE.md search in ~/nf-repo (maxdepth 3) ==="
find . -maxdepth 3 \( -name 'MR-ENTRY.md' -o -name 'BUILD-QUEUE.md' \) -print 2>/dev/null
find ~/nf-hallname ~/nf-portal52 ~/nf-accel -maxdepth 2 \( -name 'MR-ENTRY.md' -o -name 'BUILD-QUEUE.md' \) -print 2>/dev/null
echo "(end find)"
check() {
  c="$1"; label="$2"
  echo "--- $label commit $c ---"
  git cat-file -t "$c" 2>&1
  git log -1 --format='%H %s %ci' "$c" 2>&1
  git merge-base --is-ancestor "$c" HEAD 2>/dev/null; echo "is_ancestor_of_HEAD_exit=$?"
  git merge-base --is-ancestor "$c" origin/exo 2>/dev/null; echo "is_ancestor_of_origin_exo_exit=$?"
  echo "show --stat:"
  git show --stat --format='%H %s' "$c" 2>&1 | head -80
}
echo "===== F-GAME-50 ====="
git rev-parse purge-barrow-name 2>&1; git rev-parse origin/purge-barrow-name 2>&1
check e198dd71cf2f4be68a9b522068e8dfff53575f52 F-GAME-50
echo "===== F-GAME-52 ====="
git rev-parse portal-routing-f52 2>&1; git rev-parse origin/portal-routing-f52 2>&1
check ab70eebd325cc0c1fe08362a29adf1f055eac494 F-GAME-52a
check 7825b2c6468176ed674fc941e2f00967b0f98941 F-GAME-52b
echo "log portal-routing-f52 vs HEAD:"
git log --oneline HEAD..portal-routing-f52 2>&1 | head -20
git log --oneline portal-routing-f52..HEAD 2>&1 | head -20
echo "===== F-GAME-51 ====="
git rev-parse accel-motion 2>&1; git rev-parse origin/accel-motion 2>&1
check c1ad58d F-GAME-51-stackparent-cherrypick-of-50
check 62fc391acf53a5e9e689f48dfa8124b4d7d5d18e F-GAME-51-feature
check e1bd2d5ffd386e9807f57060685879be89829fbb F-GAME-51-amendment-EE1429
echo "log accel-motion vs HEAD:"
git log --oneline HEAD..accel-motion 2>&1 | head -20
echo "===== branch tips summary ====="
for b in purge-barrow-name portal-routing-f52 accel-motion exo; do printf '%s ' "$b"; git rev-parse "$b" 2>&1; done
for b in origin/purge-barrow-name origin/portal-routing-f52 origin/accel-motion origin/exo; do printf '%s ' "$b"; git rev-parse "$b" 2>&1; done
