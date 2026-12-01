#!/bin/bash
set +e
echo "=== CONSUMER EE1628 LAND START (demo141 = demo135 + F93 F94 F96 F97 F52 MOD) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "8bf735ef046506235ae0de97332aca0297f01eb6" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
TREE=demo141
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/$TREE" ] && { echo "$TREE EXISTS in $wt"; FOUND=1; }; done
[ "$FOUND" = "0" ] && echo "$TREE FREE everywhere" || { echo "TREE_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1628
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1628 2>&1; fi
git worktree add -b consumer-ee1628 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
cp -a builds/demo135 builds/$TREE; echo "cp_exit=$?"
echo "demo141_files=$(find builds/$TREE -type f | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/$TREE/index.html | sort | uniq -c

C135=4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91
C136=553786b36f81a1371db02cadbda2cbfeec25cd1b
C137=8ce1551a3af594bf19ff69341654297fe6e9f446
C139=531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3
C140=c1edee1893efd3124722703d383854ad64b2b7ec
C131=e63b21e324195fe35b9f1d90caf21d25129c533e
C133=f1498fc04cf1c68bf68f040c6761a94162526ee4
C138=d29ac631fe8c9ebb569cfa23e2ef8cedc209e61b
for spec in "b135 $C135 demo135" "b136 $C136 demo136" "b137 $C137 demo137" "b139 $C139 demo139" "b140 $C140 demo140" "b131 $C131 demo131" "b133 $C133 demo133" "b138 $C138 demo138"; do
  set -- $spec; d=/tmp/c1628-$1; mkdir -p $d
  for f in world.js game3.js test3.mjs page3.html build3.py music.js; do
    git show $2:builds/$3/$f > $d/$f 2>/dev/null && echo "$1 $f bytes=$(wc -c < $d/$f)" || { rm -f $d/$f; echo "$1 $f ABSENT"; }
  done
done

merge_one() {
  local f="$1" base="$2" other="$3" label="$4"
  cp "builds/$TREE/$f" /tmp/c1628-cur
  git merge-file -p --marker-size=7 /tmp/c1628-cur "$base" "$other" > "/tmp/c1628-merged-$label-$f" 2>/tmp/c1628-merge.err
  local rc=$?
  local markers=$(grep -c '^<<<<<<<' "/tmp/c1628-merged-$label-$f")
  echo "MERGE[$label] $f rc=$rc conflict_markers=$markers err=$(cat /tmp/c1628-merge.err)"
  if [ "$rc" = "0" ] && [ "$markers" = "0" ]; then cp "/tmp/c1628-merged-$label-$f" "builds/$TREE/$f"; echo "MERGE[$label] $f APPLIED_CLEAN"; return 0; fi
  echo "MERGE[$label] $f CONFLICTED - merged output saved at /tmp/c1628-merged-$label-$f, current file NOT overwritten"
  return 2
}
run_feature() {
  local label="$1" base_dir="$2" other_dir="$3"; shift 3; local files="$@"
  mkdir -p /tmp/c1628-snap-$label
  for f in $files; do cp "builds/$TREE/$f" /tmp/c1628-snap-$label/$f; done
  local FAIL=""
  for f in $files; do
    merge_one "$f" "$base_dir/$f" "$other_dir/$f" "$label" || FAIL="$FAIL $f"
  done
  if [ -n "$FAIL" ]; then
    for f in $files; do cp /tmp/c1628-snap-$label/$f "builds/$TREE/$f"; done
    echo "FEATURE[$label]=REBASE_NEEDED files:$FAIL (feature rolled back whole to pre-step state)"
  else
    echo "FEATURE[$label]=CLEAN"
  fi
  echo "--- node --check after $label ---"
  for f in $files; do case "$f" in *.js|*.mjs) node --check builds/$TREE/$f 2>&1 && echo "check $f OK";; *) echo "check $f SKIP (not js)";; esac; done
}

echo "--- STEP 1: F93 F1 aggro diagnostic (base=demo135@4cb8b3a, other=demo136@553786b) ---"
run_feature F93 /tmp/c1628-b135 /tmp/c1628-b136 game3.js page3.html test3.mjs
echo "--- STEP 2: F94 HP bars (base=demo136@553786b, other=demo137@8ce1551) ---"
run_feature F94 /tmp/c1628-b136 /tmp/c1628-b137 world.js game3.js page3.html test3.mjs
echo "--- STEP 3: F96 recoil + aggression (base=demo137@8ce1551, other=demo139@531f79a) ---"
run_feature F96 /tmp/c1628-b137 /tmp/c1628-b139 world.js test3.mjs
echo "--- STEP 4: F97 threat presentation (base=demo139@531f79a, other=demo140@c1edee1) ---"
run_feature F97 /tmp/c1628-b139 /tmp/c1628-b140 world.js game3.js test3.mjs
echo "--- STEP 5: F52 portal Slice 1 arrival (base=demo131@e63b21e, other=demo133@f1498fc) ---"
run_feature F52 /tmp/c1628-b131 /tmp/c1628-b133 world.js game3.js test3.mjs
echo "--- STEP 6: MOD music.js extraction (base=demo135@4cb8b3a, other=demo138@d29ac63) ---"
if [ -f builds/$TREE/music.js ]; then echo "music.js ALREADY EXISTS in consumer tree - MOD needs manual look"; echo "FEATURE[MOD]=REBASE_NEEDED files: music.js(exists)"; else
  cp /tmp/c1628-b138/music.js builds/$TREE/music.js; echo "music.js NEW copied from demo138 bytes=$(wc -c < builds/$TREE/music.js)"
  run_feature MOD /tmp/c1628-b135 /tmp/c1628-b138 game3.js build3.py test3.mjs
  node --check builds/$TREE/music.js 2>&1 && echo "check music.js OK"
fi
echo "--- post-land source identity checks ---"
for f in world.js game3.js test3.mjs; do cmp -s builds/$TREE/$f /tmp/c1628-b140/$f && echo "$f == demo140(F97 stack top)" || echo "$f != demo140 (expected if F52/MOD landed after)"; done
echo "status_count=$(git status --porcelain | wc -l)"
echo "=== LAND DONE (no build, no commit yet) ==="
