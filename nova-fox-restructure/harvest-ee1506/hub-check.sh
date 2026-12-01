#!/bin/sh
set -u
cd "$HOME/nf-repo" || exit 1
echo "PWD=$(pwd)"
echo "UNIX_NOW=$(date +%s)"
now=$(date +%s); echo "EE_NOW=$(( (now - 1795327200) / 420 + 1 ))"
git fetch origin; echo "FETCH_EXIT=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "HEAD_SHORT=$(git rev-parse --short HEAD)"
echo "HEAD_SUBJECT=$(git log -1 --format=%s)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
echo "REMOTE_EXO_LSREMOTE:"
git ls-remote origin refs/heads/exo
echo "TRACKED_DIRTY_COUNT=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "REBASE_NEEDED_PER_FILE:"
total=0
for f in ./*.md; do
  [ -f "$f" ] || continue
  c=$(grep -c "REBASE-NEEDED" "$f" || true)
  echo "$(basename "$f"):$c"
  total=$((total+c))
done
echo "REBASE_NEEDED_TOTAL=$total"
echo "BUILDS_LIST:"
ls builds/ 2>/dev/null | sort -V
echo "HIGHEST_DEMO:"
ls builds/ 2>/dev/null | grep -E '^demo[0-9]+$' | sort -t o -k2 -n | tail -1
ls builds/ 2>/dev/null | grep -E '^demo[0-9]+$' | sed 's/demo//' | sort -n | tail -1
