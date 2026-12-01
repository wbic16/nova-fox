#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== pre-commit HEAD/status (demo79 only) ==="
git rev-parse HEAD
git status --porcelain -- builds/demo79 | head -n 5
echo "=== add demo79 ==="
git add builds/demo79
echo "add_exit=$?"
echo "=== staged stat ==="
git diff --cached --stat | tail -n 5
echo "=== staged names (must be demo79 only) ==="
git diff --cached --name-only | sed 's|/.*||' | sort -u
git diff --cached --name-only | grep -v "^builds/demo79/" | head
echo "non_demo79_staged_above (empty=good)"
echo "=== cdp diff stat vs demo78 ==="
git diff --cached --stat -- builds/demo79/cdp_test3.mjs
echo "=== commit ==="
git commit -m "demo79: #24 harness fix (EE 1398) — touch-crossing per-attempt instrumentation (realm/pos/yaw/rift/transit/dead/gravDir), yaw=0/pitch=0 after teleportTo(8,8) before 1-4-9, per-attempt patience 60s (walkThroughRift parity) + early abort only when no rift ever armed (cdp_test3.mjs only, copied from demo78)"
echo "commit_exit=$?"
git rev-parse HEAD
git log --oneline -2
echo "=== push exo (never force) ==="
git push origin exo 2>&1
echo "push_exit=$?"
echo "=== ls-remote read-back ==="
git ls-remote origin exo
git rev-parse HEAD
