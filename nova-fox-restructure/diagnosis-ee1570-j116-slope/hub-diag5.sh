#!/bin/bash
set +e
echo "=== DIAG5 NEXT TREE + STATE EXPOSURE ==="
cd ~/nf-repo || exit 1
echo "--- builds on exo head (tail) ---"
git ls-tree --name-only HEAD builds/ | sort -V | tail -5
ls -d builds/demo110 2>&1
git branch -a | head -20
echo "demo110 in any branch tree:"
for b in $(git branch -a --format='%(refname:short)'); do git ls-tree --name-only "$b" builds/demo110 2>/dev/null | grep -q demo110 && echo "FOUND in $b"; done; echo "scan done"
echo "--- NOVA_FOX3 state exposure (is state the live object?) ---"
grep -n "state," builds/demo109/game3.js | grep -i "nova_fox3\|window" | head
grep -n "NOVA_FOX3 = \|window.NOVA_FOX3" builds/demo109/game3.js | head
L=$(grep -n "window.NOVA_FOX3" builds/demo109/game3.js | head -1 | cut -d: -f1); echo "line=$L"; sed -n "${L},$((L+8))p" builds/demo109/game3.js
echo "--- invuln / ward state at entry: does snapshot show? (info only) ---"
grep -n "invulnUntil" builds/demo109/game3.js | head -5
echo "=== DIAG5 DONE ==="
