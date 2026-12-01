#!/bin/bash
set +e
echo "=== SHIP73 LAND+UNIT-GATE START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
EXO=$(git rev-parse origin/exo); echo "origin_exo_before=$EXO"
if [ "$EXO" != "969e9c3c803c84004b827142083fe091925e7870" ]; then echo "STOP_EXO_MOVED"; exit 3; fi
echo "HEAD_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git merge --ff-only bb9ee4902dcff0df5c4adbfb0254201eaca6bf75 2>&1; echo "ff_exit=$?"
echo "HEAD_after_ff=$(git rev-parse HEAD)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_exo_after:"; git ls-remote origin exo
echo "=== PRISTINE GATE WORKTREE ==="
if [ -d ~/nf-ship73-gate ]; then echo "gate_dir_exists"; git -C ~/nf-repo worktree remove --force ~/nf-ship73-gate 2>&1; fi
git -C ~/nf-repo worktree add --detach ~/nf-ship73-gate bb9ee4902dcff0df5c4adbfb0254201eaca6bf75 2>&1; echo "worktree_add_exit=$?"
cd ~/nf-ship73-gate || exit 1
echo "gate_head=$(git rev-parse HEAD) gate_status_count=$(git status --porcelain | wc -l)"
cd builds/demo73 || exit 1
echo "=== UNIT (pristine bb9ee49) ==="
node test3.mjs > /tmp/ship73-unit-gate.txt 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/ship73-unit-gate.txt | tail -5
tail -3 /tmp/ship73-unit-gate.txt
echo "=== DONE LANDGATE ==="
