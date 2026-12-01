#!/bin/bash
set +e
echo "=== DIAG5 demo111 FREE + SPEED CONSTANTS ==="
cd ~/nf-repo || exit 1
echo "--- builds on exo head tail ---"
git ls-tree --name-only HEAD builds/ | sort -V | tail -8
ls -d builds/demo111 2>&1
echo "demo111 in any branch:"
for b in $(git branch -a --format='%(refname:short)'); do git ls-tree --name-only "$b" builds/demo111 2>/dev/null | grep -q demo111 && echo "FOUND in $b"; done; echo "branch scan done"
echo "worktrees:"; git worktree list 2>&1 | head -n 30
ls ~/nf-repo/builds/ 2>/dev/null | sort -V | tail -5
echo "--- movement speed constants game3.js ---"
grep -n "speed\|SPEED" builds/demo110/game3.js | grep -i "const\|let\|var\|= [0-9]" | head -n 60
echo "--- state.pos integration ---"
grep -n "pos.x +=\|pos.z +=\|pos.add\|vel.x\|vel.z" builds/demo110/game3.js | head -n 60
echo "--- NOVA_FOX3 exposure ---"
grep -n "window.NOVA_FOX3" builds/demo110/game3.js | head
L=$(grep -n "window.NOVA_FOX3" builds/demo110/game3.js | head -1 | cut -d: -f1); echo "line=$L"; sed -n "${L},$((L+10))p" builds/demo110/game3.js
echo "=== DIAG5 DONE ==="
