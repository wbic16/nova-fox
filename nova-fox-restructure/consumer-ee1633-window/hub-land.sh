#!/bin/bash
set +e
echo "=== CONSUMER EE1633 LAND START (demo143 = demo141 + F52 + F98 + SNAPSHOT) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
TREE=demo143
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/$TREE" ] && { echo "$TREE EXISTS in $wt"; FOUND=1; }; done
[ "$FOUND" = "0" ] && echo "$TREE FREE everywhere" || { echo "TREE_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1633
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1633 2>&1; fi
git worktree add -b consumer-ee1633 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"

SNAP=9ed5ac1dd174f4d5f501b7ad034d4cff5f30f968
F52C=8e8212c36d7d4e013ea9f38803e45f806c884bf7
F98C=a221824109a1834ddaff74e0d8eb35045a753b14
C141=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4
C135=4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91

echo "--- SNAPSHOT root files landed FIRST (atomic with guard below) ---"
git show $SNAP:.gitignore > .gitignore; echo "gitignore_bytes=$(wc -c < .gitignore)"
git show $SNAP:copy-tree.sh > copy-tree.sh; chmod +x copy-tree.sh; echo "copytree_bytes=$(wc -c < copy-tree.sh)"
git show $SNAP:cadence/GATE-RULES.md > cadence/GATE-RULES.md; echo "gaterules_bytes=$(wc -c < cadence/GATE-RULES.md)"

echo "--- copy tree via copy-tree.sh (rule 6) ---"
bash copy-tree.sh builds/demo141 builds/$TREE; echo "copy_exit=$?"
echo "demo143_files=$(find builds/$TREE -type f | wc -l)"
echo "demo143_snapshot_dirs=$(find builds/$TREE/assets -maxdepth 1 -type d -regextype posix-extended -regex '.*/[0-9]+' | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/$TREE/index.html | sort | uniq -c
echo "--- git check-ignore verification ---"
git check-ignore -v builds/demo143/assets/1633/nova-fox.phext; echo "checkignore_1633_exit=$?"
git check-ignore -v builds/demo143/assets/1630/nova-fox.phext; echo "checkignore_1630_exit=$?"

for spec in "b141 $C141 demo141" "b142f52 $F52C demo142" "b135 $C135 demo135" "b140f98 $F98C demo140" "b142snap $SNAP demo142"; do
  set -- $spec; d=/tmp/c1633-$1; mkdir -p $d
  for f in world.js game3.js test3.mjs build3.py; do
    git show $2:builds/$3/$f > $d/$f 2>/dev/null && echo "$1 $f bytes=$(wc -c < $d/$f)" || { rm -f $d/$f; echo "$1 $f ABSENT"; }
  done
done

merge_one() {
  local f="$1" base="$2" other="$3" label="$4"
  cp "builds/$TREE/$f" /tmp/c1633-cur
  git merge-file -p --marker-size=7 /tmp/c1633-cur "$base" "$other" > "/tmp/c1633-merged-$label-$f" 2>/tmp/c1633-merge.err
  local rc=$?
  local markers=$(grep -c '^<<<<<<<' "/tmp/c1633-merged-$label-$f")
  echo "MERGE[$label] $f rc=$rc conflict_markers=$markers err=$(cat /tmp/c1633-merge.err)"
  if [ "$rc" = "0" ] && [ "$markers" = "0" ]; then cp "/tmp/c1633-merged-$label-$f" "builds/$TREE/$f"; echo "MERGE[$label] $f APPLIED_CLEAN"; return 0; fi
  echo "MERGE[$label] $f CONFLICTED - merged output saved at /tmp/c1633-merged-$label-$f, current file NOT overwritten"
  return 2
}
run_feature() {
  local label="$1" base_dir="$2" other_dir="$3"; shift 3; local files="$@"
  mkdir -p /tmp/c1633-snap-$label
  for f in $files; do cp "builds/$TREE/$f" /tmp/c1633-snap-$label/$f; done
  local FAIL=""
  for f in $files; do
    merge_one "$f" "$base_dir/$f" "$other_dir/$f" "$label" || FAIL="$FAIL $f"
  done
  if [ -n "$FAIL" ]; then
    for f in $files; do cp /tmp/c1633-snap-$label/$f "builds/$TREE/$f"; done
    echo "FEATURE[$label]=REBASE_NEEDED files:$FAIL (feature rolled back whole to pre-step state)"
  else
    echo "FEATURE[$label]=CLEAN"
  fi
  echo "--- node --check after $label ---"
  for f in $files; do case "$f" in *.js|*.mjs) node --check builds/$TREE/$f 2>&1 && echo "check $f OK";; *) echo "check $f SKIP (not js)";; esac; done
}

echo "--- STEP 1: F52 portal Slice 1 (base=demo141@a55d61d, other=demo142@8e8212c) ---"
run_feature F52 /tmp/c1633-b141 /tmp/c1633-b142f52 world.js game3.js test3.mjs
echo "--- STEP 2: F98 license-key dialog (base=demo135@4cb8b3a, other=demo140@a221824) ---"
run_feature F98 /tmp/c1633-b135 /tmp/c1633-b140f98 game3.js test3.mjs
echo "--- STEP 3: SNAPSHOT guard build3.py (base=demo141@a55d61d, other=demo142@9ed5ac1) ---"
run_feature SNAP /tmp/c1633-b141 /tmp/c1633-b142snap build3.py
grep -n "_snapshot_git_guard" builds/$TREE/build3.py | head -5
echo "--- post-land identity checks ---"
for f in world.js game3.js test3.mjs; do cmp -s builds/$TREE/$f /tmp/c1633-b142f52/$f && echo "$f == demo142(F52 tree)" || echo "$f != demo142(F52 tree) (expected for game3/test3 if F98 landed after)"; done
cmp -s builds/$TREE/build3.py /tmp/c1633-b142snap/build3.py && echo "build3.py == snap demo142 build3.py (guard verbatim)" || echo "build3.py != snap build3.py"
echo "status_count=$(git status --porcelain | wc -l)"
echo "status_snapshot_paths=$(git status --porcelain | grep -cE 'assets/[0-9]+/')"
git status --porcelain | grep -v '^?? builds/demo143/' | head -10
echo "=== LAND DONE (no build, no commit yet) ==="
