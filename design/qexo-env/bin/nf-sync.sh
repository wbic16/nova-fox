#!/bin/bash
# nf-sync — clone-of-record sync check for Nova Fox.
# Clone of record: ~/nf-repo (wbic16/nova-fox, branch exo).
# Discipline: fetch always. Fast-forward ONLY when the working tree is fully clean
# and HEAD is strictly behind origin/exo (ff-only). Otherwise REPORT-ONLY:
# in-flight builder work in this tree is never touched, reset, or rebased by this script.
# Writes ~/nf-env/registry/sync-status.txt and prints it. Exit 0 iff fetch succeeded.
set -u
REPO="$HOME/nf-repo"
REG="$HOME/nf-env/registry"
mkdir -p "$REG"
STATUS="$REG/sync-status.txt"
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
{
  echo "nf-sync — clone-of-record check"
  echo "at: $(date -Is)  EE: $EE"
  echo "repo: $REPO"
  git -C "$REPO" fetch origin exo 2>&1 | sed 's/^/fetch: /'
  FETCH_RC=${PIPESTATUS[0]}
  echo "fetch_rc: $FETCH_RC"
  HEAD=$(git -C "$REPO" rev-parse HEAD)
  ORIGIN=$(git -C "$REPO" rev-parse origin/exo)
  BEHIND=$(git -C "$REPO" rev-list --count HEAD..origin/exo)
  AHEAD=$(git -C "$REPO" rev-list --count origin/exo..HEAD)
  echo "head: $HEAD"
  echo "origin_exo: $ORIGIN"
  echo "behind: $BEHIND  ahead: $AHEAD"
  DIRTY=$(git -C "$REPO" status --porcelain)
  if [ -n "$DIRTY" ]; then
    echo "worktree: DIRTY"
    echo "$DIRTY" | sed 's/^/  /'
  else
    echo "worktree: clean"
  fi
  if [ "$FETCH_RC" != "0" ]; then
    echo "verdict: FETCH-FAILED"
  elif [ "$BEHIND" = "0" ] && [ "$AHEAD" = "0" ]; then
    echo "verdict: SYNCED"
  elif [ -z "$DIRTY" ] && [ "$AHEAD" = "0" ]; then
    git -C "$REPO" merge --ff-only origin/exo 2>&1 | sed 's/^/ff: /'
    echo "verdict: FF-UPDATED to $(git -C "$REPO" rev-parse HEAD)"
  else
    echo "verdict: REPORT-ONLY (worktree dirty or diverged — in-flight work untouched)"
  fi
} | tee "$STATUS"
grep -q '^fetch_rc: 0$' "$STATUS"
