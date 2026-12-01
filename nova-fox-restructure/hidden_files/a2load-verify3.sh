#!/bin/bash
cd ~/nf-repo || exit 1
echo "HEADER: $(git log -1 --format='%H | %ad | %s' bc537c2)"
echo "PARENTS: $(git log -1 --format='%P' bc537c2)"
git merge-base --is-ancestor a2-move a2-load && echo "ANCESTOR: a2-move IS ancestor of a2-load" || echo "ANCESTOR: a2-move NOT ancestor of a2-load"
echo "MERGEBASE: $(git merge-base a2-load a2-move)"
echo "=== bc537c2 diff on test3.mjs only (stat) ==="
git show --stat --format= bc537c2 -- builds/demo69/test3.mjs
echo "=== bc537c2 files excluding demo69 assets ==="
git show --name-only --format= bc537c2 | grep -v 'assets/' 
echo "=== unit test run in nf-a2-load demo69 ==="
cd ~/nf-a2-load/builds/demo69 || exit 1
node test3.mjs > /tmp/a2load-unit.log 2>&1
echo "EXIT: $?"
tail -n 5 /tmp/a2load-unit.log
grep -c "FAIL" /tmp/a2load-unit.log || true
