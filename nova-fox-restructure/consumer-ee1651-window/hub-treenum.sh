#!/bin/bash
set +e
echo "=== TREE NUMBER SWEEP ==="
cd ~/nf-repo || exit 1
for n in 153 154 155 156 157 158 159 160; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  GOWN=""
  for wt in $(git -C ~/nf-greeter-repo worktree list --porcelain 2>/dev/null | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && GOWN="$GOWN $wt"; done
  echo "demo$n: nf-repo[${OWN:- FREE}] greeter[${GOWN:- FREE}] main_builds=$([ -d ~/nf-repo/builds/demo$n ] && echo YES || echo NO)"
done
echo "remote_branches_153-160:"; git ls-remote origin | grep -E "demo1(5[3-9]|60)" || echo NONE
git -C ~/nf-greeter-repo ls-remote origin | grep -E "demo1(5[3-9]|60)" || echo NONE_ARCHIVE
echo "exo_tree_153-160:"; for n in 153 154 155 156 157 158 159 160; do git ls-tree --name-only origin/exo builds/demo$n >/dev/null 2>&1 && [ -n "$(git ls-tree --name-only origin/exo builds/demo$n)" ] && echo "demo$n IN_EXO"; done; echo "exo_check_done"
echo "copy-tree.sh:"; ls builds/demo148/copy-tree.sh builds/demo142/copy-tree.sh 2>/dev/null; find . -maxdepth 3 -name "copy-tree.sh" 2>/dev/null | head -3
git -C ~/nf-ship-ee1648 ls-files builds/demo148 | grep -i "copy-tree" ; ls ~/nf-ship-ee1648/builds/demo148/*.sh 2>/dev/null
echo "=== SWEEP DONE ==="
