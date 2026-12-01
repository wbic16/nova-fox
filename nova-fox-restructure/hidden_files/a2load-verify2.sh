#!/bin/bash
cd ~/nf-repo || exit 1
echo "=== bc537c2 header ==="
git log -1 --format='%H | %ad | %s' bc537c2
echo "=== bc537c2 parents ==="
git log -1 --format='%P' bc537c2
echo "=== bc537c2 name-only ==="
git show --name-only --format= bc537c2
echo "=== ancestor check ==="
git merge-base --is-ancestor a2-move a2-load && echo "a2-move IS ancestor of a2-load" || echo "a2-move NOT ancestor of a2-load"
git merge-base a2-load a2-move
echo "=== 880b023 name-only ==="
git show --name-only --format= 880b023 | head -n 20
echo "=== diff names 6931bc2..a2-load ==="
git diff --name-only 6931bc2..a2-load
echo "=== diff names a2-move..a2-load ==="
git diff --name-only a2-move..a2-load
echo "=== test3 tail ordering in a2-load demo69 ==="
grep -n "A2-MOVE\|A2-LOAD" ~/nf-a2-load/builds/demo69/test3.mjs | head -n 40
