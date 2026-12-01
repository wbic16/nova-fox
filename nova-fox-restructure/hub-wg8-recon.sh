#!/bin/bash
set -u
cd ~/nf-gfix || { echo NO_NF_GFIX; exit 1; }
echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git log --oneline -3
git branch -a | head -20
echo "wg7 worktree:"; ls -d ~/nf-wg7 ~/nf-wg8 2>&1; git worktree list
echo "verify base object:"; git rev-parse 88d9e9cd7478dcd3885f00f9b10d4a583cafd072 2>&1
# create branch/worktree if absent
if git show-ref --verify --quiet refs/heads/wg8-terrain; then echo "branch wg8-terrain EXISTS at $(git rev-parse wg8-terrain)"; else git branch wg8-terrain 88d9e9cd7478dcd3885f00f9b10d4a583cafd072 && echo "branch created"; fi
if [ ! -d ~/nf-wg8 ]; then git worktree add ~/nf-wg8 wg8-terrain 2>&1; else echo "worktree ~/nf-wg8 exists"; fi
cd ~/nf-wg8 && echo "wg8 HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
ls builds/demo72/ | head -40
wc -l builds/demo72/world.js builds/demo72/test3.mjs builds/demo72/game3.js
grep -n "function heightAt\|function vnoise\|realmCoord\|REALM_GEN\|ITEM_SPOTS\|ARRIVAL\|barrow\|clearOfArrival\|export" builds/demo72/world.js | head -120
