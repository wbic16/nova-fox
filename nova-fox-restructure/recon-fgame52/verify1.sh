#!/bin/bash
# F-GAME-52 coordinator verification 1 — commit structure read-back
cd ~/nf-portal52 || exit 1
echo "=== branch + log ==="
git branch --show-current
git log --oneline -3
echo "=== commit stat summary ==="
git show --stat --oneline ab70eebd325cc0c1fe08362a29adf1f055eac494 | tail -5
echo "=== files outside builds/demo83 in the commit (must be 0) ==="
git show --name-only --format= ab70eebd325cc0c1fe08362a29adf1f055eac494 | grep -v "^builds/demo83/" | grep -v "^$" | wc -l
echo "=== origin/exo head (stack currency) ==="
git fetch origin 2>/dev/null; git rev-parse origin/exo
