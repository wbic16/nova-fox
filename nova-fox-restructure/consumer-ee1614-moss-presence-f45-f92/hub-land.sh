#!/bin/bash
set +e
echo "=== CONSUMER EE1614 LAND START (demo131 = demo126 + MOSS + PRESENCE + F45 + HUM) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "e0d4a6702e30dc715cc02b3fa868ee9129982868" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
TREE=demo131
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/$TREE" ] && { echo "$TREE EXISTS in $wt"; FOUND=1; }; done
[ -d ~/nf-repo/builds/$TREE ] && { echo "$TREE EXISTS in nf-repo/builds"; FOUND=1; }
[ "$FOUND" = "0" ] && echo "$TREE FREE everywhere" || { echo "TREE_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1614
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1614 2>&1; fi
git worktree add -b consumer-ee1614 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
cp -a builds/demo126 builds/$TREE; echo "cp_exit=$?"
echo "demo131_files=$(find builds/$TREE -type f | wc -l)"

HEADC=e0d4a6702e30dc715cc02b3fa868ee9129982868
MOSS=58215d2bea0c8df92a6dcf014c529081948ba3db
PRES=9db96123f9be3415cac45878e612af1f7be773e8
F45=9240f06b1d44d39492d31b7b2accdd43a6be2148
HUM=55480d04ba067d5fe6228c5c4108ce4c15ac4175
mkdir -p /tmp/c1614-base126 /tmp/c1614-moss /tmp/c1614-pres /tmp/c1614-f45 /tmp/c1614-mossbase /tmp/c1614-hum
for f in world.js game3.js test3.mjs identity.js; do
  git show $HEADC:builds/demo126/$f > /tmp/c1614-base126/$f 2>/dev/null; echo "base126 $f bytes=$(wc -c < /tmp/c1614-base126/$f)"
done
for f in world.js game3.js test3.mjs; do
  git show $MOSS:builds/demo127/$f > /tmp/c1614-moss/$f 2>/dev/null; echo "moss $f bytes=$(wc -c < /tmp/c1614-moss/$f)"
  git show $PRES:builds/demo127/$f > /tmp/c1614-pres/$f 2>/dev/null; echo "pres $f bytes=$(wc -c < /tmp/c1614-pres/$f)"
  git show $MOSS:builds/demo127/$f > /tmp/c1614-mossbase/$f 2>/dev/null
  git show $HUM:builds/demo128/$f > /tmp/c1614-hum/$f 2>/dev/null; echo "hum $f bytes=$(wc -c < /tmp/c1614-hum/$f)"
done
for f in identity.js game3.js test3.mjs; do
  git show $F45:builds/demo129/$f > /tmp/c1614-f45/$f 2>/dev/null; echo "f45 $f bytes=$(wc -c < /tmp/c1614-f45/$f)"
done

merge_one() {
  local f="$1" base="$2" other="$3" label="$4"
  cp "builds/$TREE/$f" /tmp/c1614-cur
  git merge-file -p --marker-size=7 /tmp/c1614-cur "$base" "$other" > "/tmp/c1614-merged-$label-$f" 2>/tmp/c1614-merge.err
  local rc=$?
  local markers=$(grep -c '^<<<<<<<' "/tmp/c1614-merged-$label-$f")
  echo "MERGE[$label] $f rc=$rc conflict_markers=$markers err=$(cat /tmp/c1614-merge.err)"
  if [ "$rc" = "0" ] && [ "$markers" = "0" ]; then cp "/tmp/c1614-merged-$label-$f" "builds/$TREE/$f"; echo "MERGE[$label] $f APPLIED_CLEAN"; return 0; fi
  echo "MERGE[$label] $f CONFLICTED — merged output saved at /tmp/c1614-merged-$label-$f, current file NOT overwritten"
  return 2
}

run_feature() {
  local label="$1" base_dir="$2" other_dir="$3"; shift 3; local files="$@"
  mkdir -p /tmp/c1614-snap-$label
  for f in $files; do cp "builds/$TREE/$f" /tmp/c1614-snap-$label/$f; done
  local FAIL=""
  for f in $files; do
    merge_one "$f" "$base_dir/$f" "$other_dir/$f" "$label" || FAIL="$FAIL $f"
  done
  if [ -n "$FAIL" ]; then
    for f in $files; do cp /tmp/c1614-snap-$label/$f "builds/$TREE/$f"; done
    echo "FEATURE[$label]=REBASE_NEEDED files:$FAIL (feature rolled back to pre-step state)"
  else
    echo "FEATURE[$label]=CLEAN"
  fi
  echo "--- node --check after $label ---"
  for f in $files; do node --check builds/$TREE/$f 2>&1 && echo "check $f OK"; done
}

echo "--- STEP 1: MOSS delta (base=demo126@e0d4a67, other=demo127@58215d2) ---"
run_feature MOSS /tmp/c1614-base126 /tmp/c1614-moss world.js game3.js test3.mjs
echo "--- STEP 2: PRESENCE delta (base=demo126@e0d4a67, other=demo127@9db9612) ---"
run_feature PRES /tmp/c1614-base126 /tmp/c1614-pres world.js game3.js test3.mjs
echo "--- STEP 3: F45 delta (base=demo126@e0d4a67, other=demo129@9240f06) ---"
run_feature F45 /tmp/c1614-base126 /tmp/c1614-f45 identity.js game3.js test3.mjs
echo "--- STEP 4: HUM delta STACKED ON MOSS (base=demo127-moss@58215d2, other=demo128@55480d0) ---"
run_feature HUM /tmp/c1614-mossbase /tmp/c1614-hum world.js game3.js test3.mjs
echo "--- pin spot counts ---"
echo "moss_pins=$(grep -c 'moss:' builds/$TREE/test3.mjs)"
echo "hum_section=$(grep -c 'F-GAME-92\|HUM_' builds/$TREE/test3.mjs | head -1)"
echo "status_count=$(git status --porcelain | wc -l)"
echo "=== LAND DONE (no build, no commit yet) ==="
