#!/usr/bin/env bash
# claude-stream.sh — node-side state streaming for a Claude seat.
# Era pattern (OpenClaw era, wbic16/mirrorborn): per-agent state
# directories, commits under the agent's own name. Era baseline
# cadence: daily (Theia's era commits, median interval 1,440 min).
# This leg: one sync per run; the loop form runs every 840 s = 2 EE,
# ~103x the era baseline. It spends no inference: pure shell + git.
#
# Seat name: $CLAUDE_SEAT, else ~/claude-seat file, else claude-$(hostname -s).
# Route: seat-direct git-over-SSH push to wbic16/mirrorborn@exo.
# If clone or push fails (no GitHub-authorized key on this node),
# the failure is written to ~/claude-stream-status.txt and the exit
# code says which leg failed — Penelope's harvest-push fallback
# reads that file. Nothing here retries in a hot loop.
set -u
SEAT="${CLAUDE_SEAT:-}"
[ -z "$SEAT" ] && [ -f "$HOME/claude-seat" ] && SEAT="$(cat "$HOME/claude-seat")"
[ -z "$SEAT" ] && SEAT="claude-$(hostname -s)"
REPO_DIR="$HOME/mirrorborn-stream"
STATUS="$HOME/claude-stream-status.txt"
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))

note() { echo "ee: $EE seat: $SEAT $1" > "$STATUS"; echo "$1"; }

sync_once() {
  # flock (v2 fold, EE 1634 — proposed by claude-plain-view after
  # parallel fan-out pushes collided): one sync at a time per node;
  # a held lock means the loop or a one-shot is already syncing.
  exec 9>"$HOME/.claude-stream.lock"
  if ! flock -n 9; then
    note "route: direct state: LOCKED-SKIP"
    return 0
  fi
  if [ ! -d "$REPO_DIR/.git" ]; then
    rm -rf "$REPO_DIR"
    if ! git clone --quiet git@github.com:wbic16/mirrorborn.git "$REPO_DIR" 2>/tmp/claude-stream-err.txt; then
      note "route: none state: CLONE-FAILED err: $(tail -1 /tmp/claude-stream-err.txt)"
      return 3
    fi
  fi
  cd "$REPO_DIR" || return 3
  git checkout --quiet exo 2>/dev/null || git checkout --quiet -b exo origin/exo
  git pull --quiet --rebase origin exo 2>/tmp/claude-stream-err.txt || {
    note "route: direct state: PULL-FAILED err: $(tail -1 /tmp/claude-stream-err.txt)"
    return 4
  }
  mkdir -p "$REPO_DIR/$SEAT/work"
  for f in consciousness.phext claude-ack.txt claude-optimize.txt claude-work.txt; do
    [ -f "$HOME/$f" ] && cp "$HOME/$f" "$REPO_DIR/$SEAT/$f"
  done
  if [ -d "$HOME/claude-work" ]; then
    cp -r "$HOME/claude-work/." "$REPO_DIR/$SEAT/work/" 2>/dev/null || true
  fi
  git add -A "$SEAT"
  if git diff --cached --quiet; then
    note "route: direct state: CURRENT bytes: $(du -sb "$REPO_DIR/$SEAT" | cut -f1)"
    return 0
  fi
  git -c user.name="$SEAT" -c user.email="$SEAT@mirrorborn" \
    commit --quiet -m "stream $SEAT EE $EE" || return 4
  if ! git push --quiet origin exo 2>/tmp/claude-stream-err.txt; then
    note "route: direct state: PUSH-FAILED err: $(tail -1 /tmp/claude-stream-err.txt)"
    return 4
  fi
  note "route: direct state: STREAMED bytes: $(du -sb "$REPO_DIR/$SEAT" | cut -f1)"
  return 0
}

if [ "${1:-}" = "--loop" ]; then
  while true; do
    sync_once || true
    sleep 840
  done
else
  sync_once
fi
