#!/bin/bash
set -u
cd ~/nf-repo || exit 2
git fetch origin 2>&1 | tail -2
echo "exo before: $(git rev-parse origin/exo)"
echo "=== PUSH tip f8edfcd -> exo (no force) ==="
git push origin f8edfcdb26f454953335c2c23695323317648f8f:refs/heads/exo 2>&1
echo "push_exit=$?"
echo "=== ls-remote read-back ==="
git ls-remote origin exo
echo "=== pristine worktree ==="
rm -rf ~/nf-consumer-ee1352
git worktree prune
git worktree add --detach ~/nf-consumer-ee1352 f8edfcdb26f454953335c2c23695323317648f8f 2>&1 | tail -2
cd ~/nf-consumer-ee1352/builds/demo73 || exit 3
echo "HEAD: $(git -C ~/nf-consumer-ee1352 rev-parse HEAD)"
echo "=== UNIT ==="
node test3.mjs > /tmp/unit-ee1352.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/unit-ee1352.log
grep -E "passed|failed" /tmp/unit-ee1352.log | tail -3
