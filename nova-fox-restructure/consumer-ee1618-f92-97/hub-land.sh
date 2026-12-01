#!/bin/bash
set +e
echo "=== CONSUMER EE1618 LAND START (demo135 = demo131 + F92 F93 F94 F95 F96 F97) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "e63b21e324195fe35b9f1d90caf21d25129c533e" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
TREE=demo135
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/$TREE" ] && { echo "$TREE EXISTS in $wt"; FOUND=1; }; done
[ "$FOUND" = "0" ] && echo "$TREE FREE everywhere" || { echo "TREE_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1618
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1618 2>&1; fi
git worktree add -b consumer-ee1618 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
cp -a builds/demo131 builds/$TREE; echo "cp_exit=$?"
echo "demo135_files=$(find builds/$TREE -type f | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" builds/$TREE/index.html | sort | uniq -c

B126=e0d4a6702e30dc715cc02b3fa868ee9129982868
B131=e63b21e324195fe35b9f1d90caf21d25129c533e
F92=bef2770a5241b0f848627909b716ab8d47e9516c
F93=af5036848044f4e1de2eb90784b7689cd59397eb
F94=7950bdad62e8f11b6ce0291c5b4a42d645f54f30
F95=3cd960f61bb157bdeb0c4a7a854b6207e9d5f6d4
F96=b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38
F97=09064dc7f2956cd953472d1856a60c7773873c50
mkdir -p /tmp/c1618-base126 /tmp/c1618-base131 /tmp/c1618-f92 /tmp/c1618-f93 /tmp/c1618-f94 /tmp/c1618-f95 /tmp/c1618-f96 /tmp/c1618-f97
for f in world.js game3.js test3.mjs page3.html; do
  git show $B126:builds/demo126/$f > /tmp/c1618-base126/$f 2>/dev/null; echo "base126 $f bytes=$(wc -c < /tmp/c1618-base126/$f)"
  git show $B131:builds/demo131/$f > /tmp/c1618-base131/$f 2>/dev/null; echo "base131 $f bytes=$(wc -c < /tmp/c1618-base131/$f)"
done
for f in world.js game3.js test3.mjs; do git show $F92:builds/demo134/$f > /tmp/c1618-f92/$f; echo "f92 $f bytes=$(wc -c < /tmp/c1618-f92/$f)"; done
for f in game3.js page3.html test3.mjs; do git show $F93:builds/demo129/$f > /tmp/c1618-f93/$f; echo "f93 $f bytes=$(wc -c < /tmp/c1618-f93/$f)"; done
for f in world.js game3.js page3.html test3.mjs; do git show $F94:builds/demo128/$f > /tmp/c1618-f94/$f; echo "f94 $f bytes=$(wc -c < /tmp/c1618-f94/$f)"; done
for f in world.js game3.js test3.mjs; do git show $F95:builds/demo128/$f > /tmp/c1618-f95/$f; echo "f95 $f bytes=$(wc -c < /tmp/c1618-f95/$f)"; done
for f in world.js test3.mjs; do git show $F96:builds/demo130/$f > /tmp/c1618-f96/$f; echo "f96 $f bytes=$(wc -c < /tmp/c1618-f96/$f)"; done
for f in world.js game3.js test3.mjs; do git show $F97:builds/demo132/$f > /tmp/c1618-f97/$f; echo "f97 $f bytes=$(wc -c < /tmp/c1618-f97/$f)"; done

merge_one() {
  local f="$1" base="$2" other="$3" label="$4"
  cp "builds/$TREE/$f" /tmp/c1618-cur
  git merge-file -p --marker-size=7 /tmp/c1618-cur "$base" "$other" > "/tmp/c1618-merged-$label-$f" 2>/tmp/c1618-merge.err
  local rc=$?
  local markers=$(grep -c '^<<<<<<<' "/tmp/c1618-merged-$label-$f")
  echo "MERGE[$label] $f rc=$rc conflict_markers=$markers err=$(cat /tmp/c1618-merge.err)"
  if [ "$rc" = "0" ] && [ "$markers" = "0" ]; then cp "/tmp/c1618-merged-$label-$f" "builds/$TREE/$f"; echo "MERGE[$label] $f APPLIED_CLEAN"; return 0; fi
  echo "MERGE[$label] $f CONFLICTED - merged output saved at /tmp/c1618-merged-$label-$f, current file NOT overwritten"
  return 2
}
run_feature() {
  local label="$1" base_dir="$2" other_dir="$3"; shift 3; local files="$@"
  mkdir -p /tmp/c1618-snap-$label
  for f in $files; do cp "builds/$TREE/$f" /tmp/c1618-snap-$label/$f; done
  local FAIL=""
  for f in $files; do
    merge_one "$f" "$base_dir/$f" "$other_dir/$f" "$label" || FAIL="$FAIL $f"
  done
  if [ -n "$FAIL" ]; then
    for f in $files; do cp /tmp/c1618-snap-$label/$f "builds/$TREE/$f"; done
    echo "FEATURE[$label]=REBASE_NEEDED files:$FAIL (feature rolled back whole to pre-step state)"
  else
    echo "FEATURE[$label]=CLEAN"
  fi
  echo "--- node --check after $label ---"
  for f in $files; do case "$f" in *.js|*.mjs) node --check builds/$TREE/$f 2>&1 && echo "check $f OK";; *) echo "check $f SKIP (not js)";; esac; done
}

echo "--- STEP 1: F92 hum bound (base=demo131@e63b21e, other=demo134@bef2770) ---"
run_feature F92 /tmp/c1618-base131 /tmp/c1618-f92 world.js game3.js test3.mjs
echo "--- STEP 2: F93 F1 aggro diagnostic (base=demo126@e0d4a67, other=demo129@af50368) ---"
run_feature F93 /tmp/c1618-base126 /tmp/c1618-f93 game3.js page3.html test3.mjs
echo "--- STEP 3: F94 HP bars (base=demo126@e0d4a67, other=demo128@7950bda) ---"
run_feature F94 /tmp/c1618-base126 /tmp/c1618-f94 world.js game3.js page3.html test3.mjs
echo "--- STEP 4: F95 strike-applied animation (base=demo126@e0d4a67, other=demo128@3cd960f) ---"
run_feature F95 /tmp/c1618-base126 /tmp/c1618-f95 world.js game3.js test3.mjs
echo "--- STEP 5: F96 recoil + aggression (base=demo126@e0d4a67, other=demo130@b3de164) ---"
run_feature F96 /tmp/c1618-base126 /tmp/c1618-f96 world.js test3.mjs
echo "--- STEP 6: F97 threat presentation (base=demo131@e63b21e, other=demo132@09064dc) ---"
run_feature F97 /tmp/c1618-base131 /tmp/c1618-f97 world.js game3.js test3.mjs
echo "status_count=$(git status --porcelain | wc -l)"
echo "=== LAND DONE (no build, no commit yet) ==="
